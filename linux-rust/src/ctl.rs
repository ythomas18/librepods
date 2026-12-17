//! Local control socket, used by `librepods --ctl <command>` (and the
//! `librepods-ctl` wrapper) to drive a running instance, e.g. from keyboard
//! shortcuts. Also used to keep a single instance running.

use crate::i18n::t;
use crate::bluetooth::aacp::{BatteryComponent, BatteryStatus, ControlCommandIdentifiers};
use crate::bluetooth::managers::DeviceManagers;
use crate::ui::messages::BluetoothUIMessage;
use crate::utils::send_desktop_notification;
use log::{error, info, warn};
use std::collections::HashMap;
use std::io::{Read, Write};
use std::os::unix::net::UnixStream;
use std::path::PathBuf;
use std::sync::Arc;
use std::time::Duration;
use tokio::io::{AsyncReadExt, AsyncWriteExt};
use tokio::net::UnixListener;
use tokio::sync::RwLock;
use tokio::sync::mpsc::UnboundedSender;

pub const USAGE: &str = "Usage: librepods-ctl <command>

Listening mode:
  noise:off            Off
  noise:anc            Noise Cancellation
  noise:transparency   Transparency
  noise:adaptive       Adaptive
  noise:toggle         Switch between Noise Cancellation and Transparency
  noise:next           Cycle through all modes

Conversation awareness:
  ca:on | ca:off | ca:toggle

Window:
  open                 Show the main window

Info:
  status               Print connection, mode and battery levels
                       e.g. \"connected mode=anc left=80 right=75+ case=40\" (+ = charging)
";

const COMMANDS: &[&str] = &[
    "noise:off",
    "noise:anc",
    "noise:transparency",
    "noise:adaptive",
    "noise:toggle",
    "noise:next",
    "ca:on",
    "ca:off",
    "ca:toggle",
    "open",
    "settings",
    "status",
];

pub fn socket_path() -> PathBuf {
    let dir = std::env::var("XDG_RUNTIME_DIR")
        .map(PathBuf::from)
        .unwrap_or_else(|_| std::env::temp_dir());
    dir.join("librepods.sock")
}

fn exchange(command: &str) -> std::io::Result<String> {
    let mut stream = UnixStream::connect(socket_path())?;
    stream.set_read_timeout(Some(Duration::from_secs(5)))?;
    stream.write_all(command.as_bytes())?;
    stream.shutdown(std::net::Shutdown::Write)?;
    let mut reply = String::new();
    stream.read_to_string(&mut reply)?;
    Ok(reply)
}

/// Client side of `--ctl`. Returns the process exit code.
pub fn run_client(command: &str) -> i32 {
    if command == "help" || command == "-h" || command == "--help" {
        print!("{}", USAGE);
        return 0;
    }
    if !COMMANDS.contains(&command) {
        eprintln!("Unknown command: {}\n\n{}", command, USAGE);
        return 1;
    }
    match exchange(command) {
        Ok(reply) => {
            if let Some(err) = reply.strip_prefix("error: ") {
                eprint!("{}", err);
                1
            } else {
                print!("{}", reply);
                0
            }
        }
        Err(_) => {
            eprintln!("Could not connect to librepods (is it running?)");
            1
        }
    }
}

/// If another instance is already running, ask it to show its window.
pub fn try_reopen_running_instance() -> bool {
    exchange("open").is_ok()
}

pub async fn start_server(
    device_managers: Arc<RwLock<HashMap<String, DeviceManagers>>>,
    ui_tx: UnboundedSender<BluetoothUIMessage>,
) {
    let path = socket_path();
    let _ = std::fs::remove_file(&path);
    let listener = match UnixListener::bind(&path) {
        Ok(listener) => listener,
        Err(e) => {
            error!("Failed to create control socket {}: {}", path.display(), e);
            return;
        }
    };
    info!("Control socket listening on {}", path.display());

    loop {
        let mut stream = match listener.accept().await {
            Ok((stream, _)) => stream,
            Err(e) => {
                warn!("Control socket accept failed: {}", e);
                continue;
            }
        };
        let device_managers = device_managers.clone();
        let ui_tx = ui_tx.clone();
        tokio::spawn(async move {
            let mut buf = Vec::new();
            if stream.read_to_end(&mut buf).await.is_err() {
                return;
            }
            let command = String::from_utf8_lossy(&buf).trim().to_string();
            let reply = handle_command(&command, &device_managers, &ui_tx).await;
            let _ = stream.write_all(reply.as_bytes()).await;
            let _ = stream.shutdown().await;
        });
    }
}

fn mode_name(mode: u8) -> &'static str {
    match mode {
        0x01 => t("Off"),
        0x02 => t("Noise Cancellation"),
        0x03 => t("Transparency"),
        0x04 => t("Adaptive"),
        _ => t("Unknown"),
    }
}

async fn handle_command(
    command: &str,
    device_managers: &Arc<RwLock<HashMap<String, DeviceManagers>>>,
    ui_tx: &UnboundedSender<BluetoothUIMessage>,
) -> String {
    info!("Control command received: {}", command);

    if command == "open" || command == "settings" {
        let _ = ui_tx.send(BluetoothUIMessage::OpenWindow);
        return String::new();
    }

    let aacp_manager = {
        let managers = device_managers.read().await;
        managers.values().find_map(|m| m.get_aacp())
    };
    let Some(aacp_manager) = aacp_manager else {
        return if command == "status" {
            "disconnected\n".to_string()
        } else {
            "error: no AirPods connected\n".to_string()
        };
    };

    let (statuses, battery) = {
        let state = aacp_manager.state.lock().await;
        (
            state.control_command_status_list.clone(),
            state.battery_info.clone(),
        )
    };
    let get = |id: ControlCommandIdentifiers| {
        statuses
            .iter()
            .find(|s| s.identifier == id)
            .and_then(|s| s.value.first().copied())
    };
    let mode = get(ControlCommandIdentifiers::ListeningMode).unwrap_or(0);
    let allow_off = get(ControlCommandIdentifiers::AllowOffOption) == Some(0x01);
    let conversation_awareness = get(ControlCommandIdentifiers::ConversationDetectConfig) == Some(0x01);

    let new_mode: Option<u8> = match command {
        "noise:off" => Some(0x01),
        "noise:anc" => Some(0x02),
        "noise:transparency" => Some(0x03),
        "noise:adaptive" => Some(0x04),
        "noise:toggle" => Some(if mode == 0x02 { 0x03 } else { 0x02 }),
        "noise:next" => {
            let mut cycle: Vec<u8> = vec![0x02, 0x03, 0x04];
            if allow_off {
                cycle.insert(0, 0x01);
            }
            Some(match cycle.iter().position(|&m| m == mode) {
                Some(i) => cycle[(i + 1) % cycle.len()],
                None => cycle[0],
            })
        }
        _ => None,
    };

    if let Some(value) = new_mode {
        if let Err(e) = aacp_manager
            .send_control_command(ControlCommandIdentifiers::ListeningMode, &[value])
            .await
        {
            return format!("error: failed to change listening mode: {:?}\n", e);
        }
        if command == "noise:toggle" || command == "noise:next" {
            send_desktop_notification(t("Listening Mode").to_string(), mode_name(value).to_string());
        }
        return String::new();
    }

    match command {
        "ca:on" | "ca:off" | "ca:toggle" => {
            let enable = match command {
                "ca:on" => true,
                "ca:off" => false,
                _ => !conversation_awareness,
            };
            if let Err(e) = aacp_manager
                .send_control_command(
                    ControlCommandIdentifiers::ConversationDetectConfig,
                    &[if enable { 0x01 } else { 0x02 }],
                )
                .await
            {
                return format!("error: failed to change conversation awareness: {:?}\n", e);
            }
            String::new()
        }
        "status" => {
            let mut parts = vec!["connected".to_string()];
            let mode_key = match mode {
                0x01 => "off",
                0x02 => "anc",
                0x03 => "transparency",
                0x04 => "adaptive",
                _ => "unknown",
            };
            parts.push(format!("mode={}", mode_key));
            let components = [
                (BatteryComponent::Headphone, "headset"),
                (BatteryComponent::Left, "left"),
                (BatteryComponent::Right, "right"),
                (BatteryComponent::Case, "case"),
            ];
            for (component, key) in components {
                if let Some(b) = battery
                    .iter()
                    .find(|b| b.component == component && b.status != BatteryStatus::Disconnected)
                {
                    parts.push(format!(
                        "{}={}{}",
                        key,
                        b.level,
                        if b.status == BatteryStatus::Charging { "+" } else { "" }
                    ));
                }
            }
            parts.join(" ") + "\n"
        }
        _ => format!("error: unknown command '{}'\n", command),
    }
}
