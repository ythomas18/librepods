use crate::bluetooth::aacp::{AACPManager, BatteryComponent, BatteryStatus, ControlCommandIdentifiers};
use crate::i18n::t;
use crate::devices::enums::{
    AirPodsNoiseControlMode, AirPodsState, DeviceData, DeviceInformation, DeviceState,
};
use crate::ui::window::Message;
use iced::Alignment::End;
use iced::border::Radius;
use iced::widget::button::Style;
use iced::widget::rule::FillMode;
use iced::widget::{
    Space, button, column, container, image, row, rule, scrollable, text, text_input, toggler,
};
use iced::{Background, Border, Center, Color, Element, Length, Padding, Theme};
use log::error;
use std::collections::HashMap;
use std::sync::{Arc, LazyLock};
use std::thread;
use tokio::runtime::Runtime;

// ---------------------------------------------------------------- palette

fn green() -> Color {
    Color::from_rgb8(0x30, 0xD1, 0x58)
}
fn orange() -> Color {
    Color::from_rgb8(0xFF, 0x9F, 0x0A)
}
fn red() -> Color {
    Color::from_rgb8(0xFF, 0x45, 0x3A)
}

// SF Symbols glyphs (font bundled in assets/font/sf_pro.otf)
const ICON_CHARGING: &str = "\u{1002E6}";

// ---------------------------------------------------------------- device images

// Handles are created once: a new handle per frame would re-upload the texture.
macro_rules! pod_image {
    ($name:ident, $file:literal) => {
        static $name: LazyLock<image::Handle> = LazyLock::new(|| {
            image::Handle::from_bytes(&include_bytes!(concat!("../../assets/pods/", $file))[..])
        });
    };
}
pod_image!(IMG_AIRPODS, "airpods.png");
pod_image!(IMG_POD, "pod.png");
pod_image!(IMG_POD_CASE, "pod_case.png");
pod_image!(IMG_POD3, "pod3.png");
pod_image!(IMG_POD3_CASE, "pod3_case.png");
pod_image!(IMG_POD4_CASE, "pod4_case.png");
pod_image!(IMG_PODPRO, "podpro.png");
pod_image!(IMG_PODPRO_CASE, "podpro_case.png");
pod_image!(IMG_PODMAX, "podmax.png");

/// (bud image, case image) for a model number (https://support.apple.com/en-us/109525)
fn model_images(model_number: &str, device_name: &str) -> (image::Handle, image::Handle) {
    match model_number {
        "A1523" | "A1722" | "A2032" | "A2031" => (IMG_POD.clone(), IMG_POD_CASE.clone()),
        "A2565" | "A2564" => (IMG_POD3.clone(), IMG_POD3_CASE.clone()),
        "A3053" | "A3050" | "A3054" | "A3056" | "A3055" | "A3057" => {
            (IMG_POD3.clone(), IMG_POD4_CASE.clone())
        }
        "A2084" | "A2083" | "A3047" | "A3048" | "A3049" | "A2931" | "A2699" | "A2698" => {
            (IMG_PODPRO.clone(), IMG_PODPRO_CASE.clone())
        }
        "A2096" | "A3184" => (IMG_PODMAX.clone(), IMG_PODMAX.clone()),
        _ => {
            let name = device_name.to_lowercase();
            if name.contains("max") {
                (IMG_PODMAX.clone(), IMG_PODMAX.clone())
            } else if name.contains("pro") {
                (IMG_PODPRO.clone(), IMG_PODPRO_CASE.clone())
            } else {
                (IMG_POD.clone(), IMG_POD_CASE.clone())
            }
        }
    }
}

/// Placeholder shown when no AirPods are connected
pub fn empty_state<'a>(title: &'a str, subtitle: &'a str) -> Element<'a, Message> {
    container(
        column![
            image(IMG_AIRPODS.clone())
                .width(Length::Fixed(170.0))
                .height(Length::Fixed(130.0)),
            text(title).size(18),
            text(subtitle).size(13).style(muted_text).center(),
        ]
        .spacing(10)
        .align_x(Center)
        .max_width(340.0),
    )
    .center_x(Length::Fill)
    .center_y(Length::Fill)
    .into()
}

// ---------------------------------------------------------------- shared styles

/// Rounded "card" surface used across the UI.
pub fn card_style(theme: &Theme) -> container::Style {
    let bg = theme.palette().background;
    let dark = bg.r + bg.g + bg.b < 1.5;
    let surface = if dark {
        Color::from_rgb((bg.r + 0.045).min(1.0), (bg.g + 0.045).min(1.0), (bg.b + 0.05).min(1.0))
    } else {
        Color::WHITE
    };
    let mut style = container::Style::default();
    style.background = Some(Background::Color(surface));
    style.border = Border {
        width: 1.0,
        color: theme.palette().text.scale_alpha(0.08),
        radius: Radius::from(18.0),
    };
    style
}

pub fn muted_text(theme: &Theme) -> text::Style {
    let mut style = text::Style::default();
    style.color = Some(theme.palette().text.scale_alpha(0.65));
    style
}

pub fn section_title<'a>(label: &'a str) -> Element<'a, Message> {
    container(text(label).size(13).style(muted_text))
        .padding(Padding {
            top: 14.0,
            bottom: 4.0,
            left: 8.0,
            right: 8.0,
        })
        .into()
}

pub fn divider<'a>() -> Element<'a, Message> {
    rule::horizontal(1)
        .style(|theme: &Theme| rule::Style {
            color: theme.palette().text.scale_alpha(0.08),
            radius: Radius::from(1),
            fill_mode: FillMode::Full,
            snap: false,
        })
        .into()
}

/// Title + description on the left, a switch on the right.
pub fn toggle_row<'a>(
    title: &'a str,
    subtitle: &'a str,
    value: bool,
    on_toggle: impl Fn(bool) -> Message + 'a,
) -> Element<'a, Message> {
    row![
        column![
            text(title).size(15),
            text(subtitle).size(12).style(muted_text).width(Length::Fill),
        ]
        .spacing(2)
        .width(Length::Fill),
        toggler(value).on_toggle(on_toggle).spacing(0).size(20)
    ]
    .align_y(Center)
    .spacing(12)
    .padding(Padding {
        top: 10.0,
        bottom: 10.0,
        left: 6.0,
        right: 6.0,
    })
    .into()
}

// ---------------------------------------------------------------- battery

fn level_color(level: u8, charging: bool) -> Color {
    if charging || level > 40 {
        green()
    } else if level > 20 {
        orange()
    } else {
        red()
    }
}

fn battery_tile<'a>(picture: image::Handle, label: &'a str, level: u8, charging: bool) -> Element<'a, Message> {
    let level = level.min(100);
    let color = level_color(level, charging);
    let fill = (level as u16).max(1);
    let rest = (100 - level as u16).max(1);

    let bar = container(
        row![
            container(Space::new())
                .width(Length::FillPortion(fill))
                .height(Length::Fill)
                .style(move |_theme: &Theme| {
                    let mut style = container::Style::default();
                    style.background = Some(Background::Color(color));
                    style.border = Border::default().rounded(3);
                    style
                }),
            Space::new().width(Length::FillPortion(rest)),
        ]
        .height(Length::Fill),
    )
    .width(Length::Fixed(64.0))
    .height(Length::from(6))
    .style(|theme: &Theme| {
        let mut style = container::Style::default();
        style.background = Some(Background::Color(theme.palette().text.scale_alpha(0.1)));
        style.border = Border::default().rounded(3);
        style
    });

    column![
        image(picture)
            .width(Length::Fixed(72.0))
            .height(Length::Fixed(72.0)),
        row![
            text(format!("{}%", level)).size(20),
            text(if charging { ICON_CHARGING } else { "" })
                .size(14)
                .style(|_theme: &Theme| {
                    let mut style = text::Style::default();
                    style.color = Some(green());
                    style
                }),
        ]
        .spacing(4)
        .align_y(Center),
        bar,
        text(label).size(12).style(muted_text),
    ]
    .spacing(6)
    .align_x(Center)
    .width(Length::FillPortion(1))
    .into()
}

fn battery_section<'a>(state: &'a AirPodsState, model_number: &str) -> Element<'a, Message> {
    let (bud_img, case_img) = model_images(model_number, &state.device_name);
    let get = |component: BatteryComponent| {
        state
            .battery
            .iter()
            .find(|b| b.component == component && b.status != BatteryStatus::Disconnected)
            .map(|b| (b.level, b.status == BatteryStatus::Charging))
    };

    let mut tiles = row![].spacing(10).align_y(Center);
    let mut any = false;
    if let Some((level, charging)) = get(BatteryComponent::Headphone) {
        tiles = tiles.push(battery_tile(bud_img.clone(), t("Headphones"), level, charging));
        any = true;
    }
    if let Some((level, charging)) = get(BatteryComponent::Left) {
        tiles = tiles.push(battery_tile(bud_img.clone(), t("Left"), level, charging));
        any = true;
    }
    if let Some((level, charging)) = get(BatteryComponent::Right) {
        tiles = tiles.push(battery_tile(bud_img.clone(), t("Right"), level, charging));
        any = true;
    }
    if let Some((level, charging)) = get(BatteryComponent::Case) {
        tiles = tiles.push(battery_tile(case_img.clone(), t("Case"), level, charging));
        any = true;
    }

    if any {
        container(tiles)
            .padding(Padding {
                top: 18.0,
                bottom: 18.0,
                left: 12.0,
                right: 12.0,
            })
            .width(Length::Fill)
            .style(card_style)
            .into()
    } else {
        container(text("Waiting for battery information…").size(14).style(muted_text))
            .padding(18)
            .center_x(Length::Fill)
            .style(card_style)
            .into()
    }
}

// ---------------------------------------------------------------- listening mode

fn mode_selector<'a>(mac: &str, state: &'a AirPodsState) -> Element<'a, Message> {
    let mut modes = vec![
        (AirPodsNoiseControlMode::NoiseCancellation, t("Noise Cancellation")),
        (AirPodsNoiseControlMode::Transparency, t("Transparency")),
        (AirPodsNoiseControlMode::Adaptive, t("Adaptive")),
    ];
    if state.allow_off_mode {
        modes.insert(0, (AirPodsNoiseControlMode::Off, t("Off")));
    }
    let current = state.noise_control_mode.to_byte();

    let mut tiles = row![].spacing(8);
    for (mode, label) in modes {
        let selected = mode.to_byte() == current;
        tiles = tiles.push(
            button(
                container(text(label).size(13).center())
                    .center_x(Length::Fill)
                    .center_y(Length::Fill),
            )
            .width(Length::FillPortion(1))
            .height(Length::from(60))
            .padding(6)
            .style(move |theme: &Theme, status| {
                let hovered = matches!(status, iced::widget::button::Status::Hovered);
                let mut style = Style::default();
                if selected {
                    style.background = Some(Background::Color(theme.palette().primary));
                    style.text_color = Color::WHITE;
                } else {
                    style.background = Some(Background::Color(
                        theme.palette().text.scale_alpha(if hovered { 0.12 } else { 0.06 }),
                    ));
                    style.text_color = theme.palette().text;
                }
                style.border = Border::default().rounded(14);
                style
            })
            .on_press(Message::SetNoiseMode(mac.to_string(), mode.clone())),
        );
    }

    container(tiles).padding(10).style(card_style).into()
}

// ---------------------------------------------------------------- main view

pub fn airpods_view<'a>(
    mac: &'a str,
    devices_list: &HashMap<String, DeviceData>,
    state: &'a AirPodsState,
    aacp_manager: Arc<AACPManager>,
) -> iced::widget::Container<'a, Message> {
    let mac_owned = mac.to_string();
    let model_number = match devices_list.get(mac).and_then(|d| d.information.as_ref()) {
        Some(DeviceInformation::AirPods(info)) => info.model_number.clone(),
        _ => String::new(),
    };

    // Header
    let status_pill = container(text("● Connected").size(12).style(|_theme: &Theme| {
        let mut style = text::Style::default();
        style.color = Some(green());
        style
    }))
    .padding(Padding {
        top: 3.0,
        bottom: 3.0,
        left: 10.0,
        right: 10.0,
    })
    .style(|_theme: &Theme| {
        let mut style = container::Style::default();
        style.background = Some(Background::Color(green().scale_alpha(0.15)));
        style.border = Border::default().rounded(12);
        style
    });
    let header = column![text(state.device_name.clone()).size(28), status_pill]
    .spacing(6)
    .padding(Padding {
        top: 0.0,
        bottom: 6.0,
        left: 4.0,
        right: 4.0,
    });

    // Audio
    let audio_card = container(column![
        toggle_row(
            t("Conversation Awareness"),
            t("Lowers media volume and boosts voices when you start speaking."),
            state.conversation_awareness_enabled,
            {
                let mac = mac_owned.clone();
                move |on| Message::SetToggle(mac.clone(), ControlCommandIdentifiers::ConversationDetectConfig, on)
            },
        ),
        divider(),
        toggle_row(
            t("Personalized Volume"),
            t("Adjusts the volume in response to your environment."),
            state.personalized_volume_enabled,
            {
                let mac = mac_owned.clone();
                move |on| Message::SetToggle(mac.clone(), ControlCommandIdentifiers::AdaptiveVolumeConfig, on)
            },
        ),
    ])
    .padding(Padding {
        top: 4.0,
        bottom: 4.0,
        left: 12.0,
        right: 12.0,
    })
    .style(card_style);

    // Controls
    let controls_card = container(column![
        toggle_row(
            t("Off Listening Mode"),
            t("Include an Off option in listening modes. Loud sounds are not reduced when set to Off."),
            state.allow_off_mode,
            {
                let mac = mac_owned.clone();
                move |on| Message::SetToggle(mac.clone(), ControlCommandIdentifiers::AllowOffOption, on)
            },
        ),
        divider(),
        toggle_row(
            t("Volume Swipe"),
            t("Swipe up or down on the stem to change the volume (AirPods Pro 2)."),
            state.volume_swipe_enabled,
            {
                let mac = mac_owned.clone();
                move |on| Message::SetToggle(mac.clone(), ControlCommandIdentifiers::VolumeSwipeMode, on)
            },
        ),
        divider(),
        toggle_row(
            t("Noise Control with One AirPod"),
            t("Allow Noise Cancellation when wearing a single AirPod (uses more battery)."),
            state.one_bud_anc_enabled,
            {
                let mac = mac_owned.clone();
                move |on| Message::SetToggle(mac.clone(), ControlCommandIdentifiers::OneBudAncMode, on)
            },
        ),
    ])
    .padding(Padding {
        top: 4.0,
        bottom: 4.0,
        left: 12.0,
        right: 12.0,
    })
    .style(card_style);

    // Rename (same behaviour as upstream: sent on every edit)
    let aacp_manager_for_rename = aacp_manager.clone();
    let rename_card = container(
        row![
            text("Name").size(15),
            Space::new().width(Length::Fill),
            text_input("", &state.device_name)
                .padding(Padding {
                    top: 5.0,
                    bottom: 5.0,
                    left: 10.0,
                    right: 10.0,
                })
                .style(|theme: &Theme, _status| text_input::Style {
                    background: Background::Color(Color::TRANSPARENT),
                    border: Default::default(),
                    icon: Default::default(),
                    placeholder: theme.palette().text.scale_alpha(0.7),
                    value: theme.palette().text,
                    selection: theme.palette().primary.scale_alpha(0.4),
                })
                .align_x(End)
                .on_input({
                    let mac = mac_owned.clone();
                    let state = state.clone();
                    move |new_name| {
                        let aacp_manager = aacp_manager_for_rename.clone();
                        run_async_in_thread({
                            let new_name = new_name.clone();
                            async move {
                                if let Err(e) = aacp_manager.send_rename_packet(&new_name).await {
                                    error!("Failed to send rename packet: {:?}", e);
                                }
                            }
                        });
                        let mut state = state.clone();
                        state.device_name = new_name.clone();
                        Message::StateChanged(mac.to_string(), DeviceState::AirPods(state))
                    }
                })
        ]
        .align_y(Center),
    )
    .padding(Padding {
        top: 6.0,
        bottom: 6.0,
        left: 18.0,
        right: 12.0,
    })
    .style(card_style);

    // Device information
    let mut information: Element<'a, Message> = Space::new().into();
    if let Some(device) = devices_list.get(mac) {
        if let Some(DeviceInformation::AirPods(ref info)) = device.information {
            information = column![
                section_title(t("Device Information")),
                container(column![
                    info_row(t("Model Number"), info.model_number.clone(), false),
                    info_row(t("Manufacturer"), info.manufacturer.clone(), false),
                    info_row(t("Serial Number"), info.serial_number.clone(), true),
                    info_row(t("Left Serial Number"), info.left_serial_number.clone(), true),
                    info_row(t("Right Serial Number"), info.right_serial_number.clone(), true),
                    info_row(t("Firmware"), info.version1.clone(), false),
                    info_row(t("Version 2"), info.version2.clone(), false),
                    info_row(t("Version 3"), info.version3.clone(), false),
                ])
                .padding(Padding {
                    top: 6.0,
                    bottom: 6.0,
                    left: 12.0,
                    right: 12.0,
                })
                .style(card_style),
                text("Click a serial number to copy it.").size(11).style(muted_text),
            ]
            .spacing(6)
            .into();
        } else {
            error!("Expected AirPodsInformation for device {}, got something else", mac);
        }
    }

    let content = column![
        header,
        battery_section(state, &model_number),
        section_title(t("Listening Mode")),
        mode_selector(mac, state),
        section_title(t("Audio")),
        audio_card,
        section_title(t("Controls")),
        controls_card,
        section_title(t("General")),
        rename_card,
        information,
    ]
    .spacing(6)
    .padding(24)
    .max_width(760.0);

    container(scrollable(container(content).center_x(Length::Fill)).height(Length::Fill))
        .width(Length::Fill)
        .height(Length::Fill)
}

fn info_row<'a>(label: &'a str, value: String, copy: bool) -> Element<'a, Message> {
    let value_widget: Element<'a, Message> = if copy {
        button(text(value.clone()).size(14))
            .style(|theme: &Theme, _status| {
                let mut style = Style::default();
                style.text_color = theme.palette().text;
                style.background = Some(Background::Color(Color::TRANSPARENT));
                style
            })
            .padding(0)
            .on_press(Message::CopyToClipboard(value))
            .into()
    } else {
        text(value).size(14).into()
    };
    row![
        text(label).size(14).style(muted_text),
        Space::new().width(Length::Fill),
        value_widget
    ]
    .align_y(Center)
    .padding(Padding {
        top: 6.0,
        bottom: 6.0,
        left: 6.0,
        right: 6.0,
    })
    .into()
}

pub fn run_async_in_thread<F>(fut: F)
where
    F: Future<Output = ()> + Send + 'static,
{
    thread::spawn(move || {
        let rt = Runtime::new().unwrap();
        rt.block_on(fut);
    });
}
