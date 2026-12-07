//! Windows branding. Server selection remains the upstream public default.
pub const APP_NAME: &str = "JMJ Dostęp Zdalny";
pub const APP_ID: &str = "jmj-remote";

#[cfg(target_os = "windows")]
pub fn init_branding() {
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
    #[test]
    fn polish_display_name_has_a_valid_uri_and_registry_identifier() {
        assert_eq!(super::app_id(super::APP_NAME), "jmj-remote");
        assert_eq!(super::app_id("RustDesk"), "rustdesk");
        assert_eq!(super::app_id("AnotherClient"), "anotherclient");
    }
}
