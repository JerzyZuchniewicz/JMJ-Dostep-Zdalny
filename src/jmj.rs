//! Windows branding. Server selection remains the upstream public default.
pub const APP_NAME: &str = "JMJ Dostęp Zdalny";
pub const APP_ID: &str = "jmj-remote";

// Fail closed for Windows builds outside the release workflow.
pub fn receive_only() -> bool {
    cfg!(windows) && !matches!(option_env!("JMJ_EDITION"), Some("Serwis"))
}

#[cfg(target_os = "windows")]
pub fn apply_client_policy() {
    if !receive_only() {
        return;
    }
    let mut settings = hbb_common::config::HARD_SETTINGS
        .write()
        .unwrap_or_else(|e| e.into_inner());
    for (name, value) in [
        ("conn-type", "incoming"),
        ("disable-account", "Y"),
        ("disable-ab", "Y"),
    ] {
        settings.insert(name.to_owned(), value.to_owned());
    }
}

#[cfg(target_os = "windows")]
pub fn init_branding() {
    apply_client_policy();
    *hbb_common::config::APP_NAME.write().unwrap() = APP_NAME.to_owned();
}

pub fn app_id(name: &str) -> String {
    if name == APP_NAME {
        APP_ID.to_owned()
    } else {
        name.to_lowercase()
    }
}

#[cfg(test)]
mod tests {
    #[cfg(windows)]
    #[test]
    fn edition_is_baked_into_the_windows_binary() {
        super::apply_client_policy();
        if option_env!("JMJ_EDITION") == Some("Serwis") {
            assert!(!super::receive_only());
        } else {
            assert!(super::receive_only());
            assert!(hbb_common::config::is_incoming_only());
            assert!(hbb_common::config::is_disable_ab());
            assert!(hbb_common::config::is_disable_account());
        }
    }

    #[test]
    fn polish_display_name_has_a_valid_uri_and_registry_identifier() {
        assert_eq!(super::app_id(super::APP_NAME), "jmj-remote");
        assert_eq!(super::app_id("RustDesk"), "rustdesk");
        assert_eq!(super::app_id("AnotherClient"), "anotherclient");
    }
}
