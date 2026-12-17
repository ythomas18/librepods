//! Minimal translations without extra dependencies.
//! French is used when LIBREPODS_LANG, LC_ALL, LC_MESSAGES or LANG starts with "fr".

use std::sync::OnceLock;

fn is_french() -> bool {
    static FRENCH: OnceLock<bool> = OnceLock::new();
    *FRENCH.get_or_init(|| {
        for var in ["LIBREPODS_LANG", "LC_ALL", "LC_MESSAGES", "LANG"] {
            if let Ok(value) = std::env::var(var)
                && !value.is_empty()
            {
                return value.starts_with("fr");
            }
        }
        false
    })
}

/// Translate a UI string (returns the English text when no translation exists)
pub fn t(text: &'static str) -> &'static str {
    if !is_french() {
        return text;
    }
    match text {
        "Adaptive" => "Adaptatif",
        "Add" => "Ajouter",
        "Add Device" => "Ajouter l'appareil",
        "Add these commands as custom shortcuts in your desktop keyboard settings (GNOME: Settings → Keyboard → Custom Shortcuts)." => "Ajoute ces commandes comme raccourcis personnalisés dans les paramètres clavier de ton bureau (GNOME : Paramètres → Clavier → Raccourcis personnalisés).",
        "Adjusts the volume in response to your environment." => "Ajuste le volume selon ton environnement.",
        "Allow Noise Cancellation when wearing a single AirPod (uses more battery)." => "Autorise la réduction de bruit avec un seul AirPod (consomme plus de batterie).",
        "Appearance" => "Apparence",
        "Battery Status" => "État de la batterie",
        "Battery status in a terminal" => "État de la batterie dans un terminal",
        "Cancel" => "Annuler",
        "Case" => "Boîtier",
        "Click a serial number to copy it." => "Clique sur un numéro de série pour le copier.",
        "Connected" => "Connecté",
        "Connecting to your AirPods…" => "Connexion à tes AirPods…",
        "Controls" => "Commandes",
        "Conversation Awareness" => "Détection des conversations",
        "Conversation Detection" => "Détection des conversations",
        "Copy" => "Copier",
        "Cycle through all listening modes" => "Passer au mode suivant",
        "Dark" => "Sombre",
        "Device Information" => "Informations sur l'appareil",
        "Device Type:" => "Type d'appareil :",
        "Devices" => "Appareils",
        "Done" => "OK",
        "Double press = next track, triple press = previous track. Disable if your environment handles AirPods AVRCP commands natively." => "Double pression = piste suivante, triple pression = piste précédente. À désactiver si ton bureau gère déjà ces commandes des AirPods.",
        "Exit" => "Quitter",
        "General" => "Général",
        "Headphones" => "Casque",
        "Include an Off option in listening modes. Loud sounds are not reduced when set to Off." => "Ajoute le mode Désactivé aux modes d'écoute. Les sons forts ne sont pas atténués dans ce mode.",
        "Keyboard Shortcuts" => "Raccourcis clavier",
        "Left" => "Gauche",
        "Left AirPod" => "AirPod gauche",
        "Left Serial Number" => "N° de série gauche",
        "LibrePods (follow system)" => "LibrePods (suit le système)",
        "LibrePods Dark" => "LibrePods sombre",
        "LibrePods Light" => "LibrePods clair",
        "Light" => "Clair",
        "Listening Mode" => "Mode d'écoute",
        "Low battery" => "Batterie faible",
        "Low battery alerts" => "Alertes batterie faible",
        "Lowers media volume and boosts voices when you start speaking." => "Baisse le volume et met en avant les voix quand tu parles.",
        "Manufacturer" => "Fabricant",
        "Model Number" => "Modèle",
        "Name" => "Nom",
        "No AirPods detected" => "Aucun AirPods détecté",
        "No manager found for this Nothing device" => "Aucun gestionnaire pour cet appareil Nothing",
        "No new paired devices found. All paired devices are already added." => "Aucun nouvel appareil appairé : ils sont tous déjà ajoutés.",
        "No state available for this Nothing device" => "Aucun état disponible pour cet appareil Nothing",
        "No valid ATT manager found for this Nothing device" => "Aucun gestionnaire ATT valide pour cet appareil Nothing",
        "Noise Cancellation" => "Réduction de bruit",
        "Noise Cancellation ⇄ Transparency" => "Réduction de bruit ⇄ Transparence",
        "Noise Control with One AirPod" => "Réduction de bruit avec un seul AirPod",
        "Off" => "Désactivé",
        "Off Listening Mode" => "Mode d'écoute Désactivé",
        "Open Window" => "Ouvrir la fenêtre",
        "Open the case near your computer, or connect your AirPods in the Bluetooth settings." => "Ouvre le boîtier près de l'ordinateur, ou connecte tes AirPods dans les paramètres Bluetooth.",
        "Personalized Volume" => "Volume personnalisé",
        "Pick a paired device to add:" => "Choisis un appareil appairé à ajouter :",
        "Required managers or state not available for this AirPods device" => "Gestionnaires ou état indisponibles pour ces AirPods",
        "Right" => "Droit",
        "Right AirPod" => "AirPod droit",
        "Right Serial Number" => "N° de série droit",
        "Select a device" => "Sélectionne un appareil",
        "Select device type" => "Type d'appareil",
        "Select theme" => "Choisir un thème",
        "Serial Number" => "N° de série",
        "Settings" => "Paramètres",
        "Show a notification when an AirPod drops to 20% and then 10%." => "Affiche une notification quand un AirPod descend à 20 % puis 10 %.",
        "Stem press track control" => "Changer de piste avec la tige",
        "Swipe up or down on the stem to change the volume (AirPods Pro 2)." => "Glisse sur la tige pour régler le volume (AirPods Pro 2).",
        "Theme" => "Thème",
        "Toggle Conversation Awareness" => "Activer/désactiver la détection des conversations",
        "Transparency" => "Transparence",
        "Unknown" => "Inconnu",
        "Unknown Device" => "Appareil inconnu",
        "Unsupported device" => "Appareil non pris en charge",
        "Use text for battery status in tray instead of a progress bar." => "Affiche la batterie en texte dans la zone de notification au lieu d'un anneau.",
        "Use text in tray" => "Texte dans la zone de notification",
        "Volume Swipe" => "Balayage du volume",
        "Waiting for battery information…" => "En attente des informations de batterie…",
        "● Connected" => "● Connecté",
        _ => text,
    }
}
