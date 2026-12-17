use aes::Aes128;
use crate::i18n::t;
use aes::cipher::Array;
use aes::cipher::{BlockCipherEncrypt, KeyInit};
use iced::Theme;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

pub fn get_devices_path() -> PathBuf {
    let data_dir = std::env::var("XDG_DATA_HOME")
        .unwrap_or_else(|_| format!("{}/.local/share", std::env::var("HOME").unwrap_or_default()));
    PathBuf::from(data_dir)
        .join("librepods")
        .join("devices.json")
}

pub fn get_preferences_path() -> PathBuf {
    let config_dir = std::env::var("XDG_CONFIG_HOME")
        .unwrap_or_else(|_| format!("{}/.config", std::env::var("HOME").unwrap_or_default()));
    PathBuf::from(config_dir)
        .join("librepods")
        .join("preferences.json")
}

pub fn get_app_settings_path() -> PathBuf {
    let home = std::env::var("HOME").unwrap_or_default();

    let config_dir = std::env::var("XDG_CONFIG_HOME")
        .unwrap_or_else(|_| format!("{}/.config", home));

    let data_dir = std::env::var("XDG_DATA_HOME")
        .unwrap_or_else(|_| format!("{}/.local/share", home));

    let new_path = PathBuf::from(&config_dir)
        .join("librepods")
        .join("app_settings.json");

    let old_path = PathBuf::from(&data_dir)
        .join("app_settings.json");

    // migrate if needed
    if old_path.exists() && !new_path.exists() {
        if let Some(parent) = new_path.parent() {
            let _ = std::fs::create_dir_all(parent);
        }

        if std::fs::copy(&old_path, &new_path).is_ok() {
            let _ = std::fs::remove_file(&old_path);
        }
    }

    new_path
}

fn e(key: &[u8; 16], data: &[u8; 16]) -> [u8; 16] {
    let mut swapped_key = *key;
    swapped_key.reverse();
    let mut swapped_data = *data;
    swapped_data.reverse();
    let cipher = Aes128::new(&Array::from(swapped_key));
    let mut block = Array::from(swapped_data);
    cipher.encrypt_block(&mut block);
    let mut result: [u8; 16] = block.into();
    result.reverse();
    result
}

pub fn ah(k: &[u8; 16], r: &[u8; 3]) -> [u8; 3] {
    let mut r_padded = [0u8; 16];
    r_padded[..3].copy_from_slice(r);
    let encrypted = e(k, &r_padded);
    let mut hash = [0u8; 3];
    hash.copy_from_slice(&encrypted[..3]);
    hash
}

#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize)]
pub enum MyTheme {
    /// LibrePods palette, light or dark following the desktop setting
    System,
    LibrePodsLight,
    LibrePodsDark,
    Light,
    Dark,
    Dracula,
    Nord,
    SolarizedLight,
    SolarizedDark,
    GruvboxLight,
    GruvboxDark,
    CatppuccinLatte,
    CatppuccinFrappe,
    CatppuccinMacchiato,
    CatppuccinMocha,
    TokyoNight,
    TokyoNightStorm,
    TokyoNightLight,
    KanagawaWave,
    KanagawaDragon,
    KanagawaLotus,
    Moonfly,
    Nightfly,
    Oxocarbon,
    Ferra,
}

impl std::fmt::Display for MyTheme {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(match self {
            Self::System => t("LibrePods (follow system)"),
            Self::LibrePodsLight => t("LibrePods Light"),
            Self::LibrePodsDark => t("LibrePods Dark"),
            Self::Light => t("Light"),
            Self::Dark => t("Dark"),
            Self::Dracula => "Dracula",
            Self::Nord => "Nord",
            Self::SolarizedLight => "Solarized Light",
            Self::SolarizedDark => "Solarized Dark",
            Self::GruvboxLight => "Gruvbox Light",
            Self::GruvboxDark => "Gruvbox Dark",
            Self::CatppuccinLatte => "Catppuccin Latte",
            Self::CatppuccinFrappe => "Catppuccin Frappé",
            Self::CatppuccinMacchiato => "Catppuccin Macchiato",
            Self::CatppuccinMocha => "Catppuccin Mocha",
            Self::TokyoNight => "Tokyo Night",
            Self::TokyoNightStorm => "Tokyo Night Storm",
            Self::TokyoNightLight => "Tokyo Night Light",
            Self::KanagawaWave => "Kanagawa Wave",
            Self::KanagawaDragon => "Kanagawa Dragon",
            Self::KanagawaLotus => "Kanagawa Lotus",
            Self::Moonfly => "Moonfly",
            Self::Nightfly => "Nightfly",
            Self::Oxocarbon => "Oxocarbon",
            Self::Ferra => "Ferra",
        })
    }
}

impl From<MyTheme> for Theme {
    fn from(my_theme: MyTheme) -> Self {
        match my_theme {
            MyTheme::System => librepods_theme(system_prefers_dark()),
            MyTheme::LibrePodsLight => librepods_theme(false),
            MyTheme::LibrePodsDark => librepods_theme(true),
            MyTheme::Light => Theme::Light,
            MyTheme::Dark => Theme::Dark,
            MyTheme::Dracula => Theme::Dracula,
            MyTheme::Nord => Theme::Nord,
            MyTheme::SolarizedLight => Theme::SolarizedLight,
            MyTheme::SolarizedDark => Theme::SolarizedDark,
            MyTheme::GruvboxLight => Theme::GruvboxLight,
            MyTheme::GruvboxDark => Theme::GruvboxDark,
            MyTheme::CatppuccinLatte => Theme::CatppuccinLatte,
            MyTheme::CatppuccinFrappe => Theme::CatppuccinFrappe,
            MyTheme::CatppuccinMacchiato => Theme::CatppuccinMacchiato,
            MyTheme::CatppuccinMocha => Theme::CatppuccinMocha,
            MyTheme::TokyoNight => Theme::TokyoNight,
            MyTheme::TokyoNightStorm => Theme::TokyoNightStorm,
            MyTheme::TokyoNightLight => Theme::TokyoNightLight,
            MyTheme::KanagawaWave => Theme::KanagawaWave,
            MyTheme::KanagawaDragon => Theme::KanagawaDragon,
            MyTheme::KanagawaLotus => Theme::KanagawaLotus,
            MyTheme::Moonfly => Theme::Moonfly,
            MyTheme::Nightfly => Theme::Nightfly,
            MyTheme::Oxocarbon => Theme::Oxocarbon,
            MyTheme::Ferra => Theme::Ferra,
        }
    }
}

/// Apple-like palette used by the redesigned UI (built once, then cloned)
pub fn librepods_theme(dark: bool) -> Theme {
    static LIGHT: std::sync::LazyLock<Theme> = std::sync::LazyLock::new(|| build_librepods_theme(false));
    static DARK: std::sync::LazyLock<Theme> = std::sync::LazyLock::new(|| build_librepods_theme(true));
    if dark { DARK.clone() } else { LIGHT.clone() }
}

fn build_librepods_theme(dark: bool) -> Theme {
    use iced::Color;
    let mut palette = if dark { Theme::Dark.palette() } else { Theme::Light.palette() };
    if dark {
        palette.background = Color::from_rgb8(0x0E, 0x10, 0x14);
        palette.text = Color::from_rgb8(0xF3, 0xF5, 0xF8);
    } else {
        palette.background = Color::from_rgb8(0xF2, 0xF3, 0xF7);
        palette.text = Color::from_rgb8(0x11, 0x13, 0x18);
    }
    palette.primary = Color::from_rgb8(0x0A, 0x84, 0xFF);
    palette.success = Color::from_rgb8(0x30, 0xD1, 0x58);
    palette.danger = Color::from_rgb8(0xFF, 0x45, 0x3A);
    let name = if dark { t("LibrePods Dark") } else { t("LibrePods Light") };
    Theme::custom(name.to_string(), palette)
}

/// Desktop dark mode preference (GNOME/KDE expose it through gsettings).
/// Read once at startup.
pub fn system_prefers_dark() -> bool {
    static DARK: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *DARK.get_or_init(|| {
        std::process::Command::new("gsettings")
            .args(["get", "org.gnome.desktop.interface", "color-scheme"])
            .output()
            .map(|o| String::from_utf8_lossy(&o.stdout).contains("dark"))
            .unwrap_or(false)
    })
}

/// Whether low battery notifications are enabled (app_settings.json, default: on)
pub fn low_battery_alerts_enabled() -> bool {
    std::fs::read_to_string(get_app_settings_path())
        .ok()
        .and_then(|s| serde_json::from_str::<serde_json::Value>(&s).ok())
        .and_then(|v| v.get("low_battery_alerts").cloned())
        .and_then(|v| serde_json::from_value(v).ok())
        .unwrap_or(true)
}

/// Show a desktop notification through org.freedesktop.Notifications.
/// Runs on its own thread so it never blocks the caller.
pub fn send_desktop_notification(summary: String, body: String) {
    std::thread::spawn(move || {
        use dbus::arg::{RefArg, Variant};
        use dbus::blocking::Connection;
        use std::collections::HashMap;

        let conn = match Connection::new_session() {
            Ok(conn) => conn,
            Err(e) => {
                log::warn!("Cannot connect to the session bus for notifications: {}", e);
                return;
            }
        };
        let proxy = conn.with_proxy(
            "org.freedesktop.Notifications",
            "/org/freedesktop/Notifications",
            std::time::Duration::from_millis(3000),
        );
        let actions: Vec<&str> = Vec::new();
        let hints: HashMap<&str, Variant<Box<dyn RefArg>>> = HashMap::new();
        let result: Result<(u32,), dbus::Error> = proxy.method_call(
            "org.freedesktop.Notifications",
            "Notify",
            (
                "LibrePods",
                0u32,
                "audio-headphones",
                summary.as_str(),
                body.as_str(),
                actions,
                hints,
                5000i32,
            ),
        );
        if let Err(e) = result {
            log::warn!("Failed to send notification: {}", e);
        }
    });
}
