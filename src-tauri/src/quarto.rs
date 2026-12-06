use std::{
    path::{Component, Path, PathBuf, Prefix},
    process::Command,
};

pub(super) fn configure(command: &mut Command, payload: &Path) {
    let quarto = executable(payload);
    // Apps written for 0.2.5 may still read SHINYTAURI_QUARTO.
    if quarto.is_file() {
        command
            .env("R2BUNDLEBOX_QUARTO", &quarto)
            .env("SHINYTAURI_QUARTO", &quarto);
    } else {
        command
            .env_remove("R2BUNDLEBOX_QUARTO")
            .env_remove("SHINYTAURI_QUARTO");
    }
}

fn executable(payload: &Path) -> PathBuf {
    // Quarto converts its resource paths to file URLs and rejects the verbatim prefix.
    let mut components = payload.components();
    let prefix = match components.next() {
        Some(Component::Prefix(prefix)) => Some(prefix.kind()),
        _ => None,
    };
    let payload = match prefix {
        Some(Prefix::VerbatimDisk(drive)) => {
            PathBuf::from(format!("{}:", char::from(drive))).join(components.as_path())
        }
        Some(Prefix::VerbatimUNC(server, share)) => Path::new(r"\\")
            .join(server)
            .join(share)
            .join(components.as_path()),
        _ => payload.to_owned(),
    };
    payload.join("quarto").join("bin").join("quarto.exe")
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::OsStr;

    #[test]
    fn current_and_legacy_apps_receive_only_the_bundled_quarto() {
        let dir = tempfile::tempdir().unwrap();
        let quarto = executable(dir.path());
        std::fs::create_dir_all(quarto.parent().unwrap()).unwrap();
        std::fs::write(&quarto, b"fixture").unwrap();
        let mut command = Command::new("Rterm.exe");
        for expected in [Some(quarto.as_os_str()), None] {
            if expected.is_none() {
                std::fs::remove_file(&quarto).unwrap();
            }
            configure(&mut command, dir.path());
            for key in ["R2BUNDLEBOX_QUARTO", "SHINYTAURI_QUARTO"] {
                assert_eq!(
                    command.get_envs().find(|(k, _)| *k == OsStr::new(key)),
                    Some((OsStr::new(key), expected))
                );
            }
        }
    }

    #[test]
    #[cfg(windows)]
    fn bundled_quarto_uses_a_regular_drive_path() {
        let expected = Path::new(r"C:\集計 アプリ\offline\quarto\bin\quarto.exe");
        for payload in [r"\\?\C:\集計 アプリ\offline", r"C:\集計 アプリ\offline"] {
            assert_eq!(executable(Path::new(payload)), expected);
        }
    }

    #[test]
    #[cfg(windows)]
    fn bundled_quarto_preserves_the_network_share() {
        let expected = Path::new(r"\\server\share\集計 アプリ\offline\quarto\bin\quarto.exe");
        for payload in [
            r"\\?\UNC\server\share\集計 アプリ\offline",
            r"\\server\share\集計 アプリ\offline",
        ] {
            assert_eq!(executable(Path::new(payload)), expected);
        }
    }
}
