//! Starts Evie's language server for Zed.
//!
//! The server is the one the VS Code extension uses: a Node program
//! (server.js) that runs Evie's own analysis compiled to WebAssembly
//! (evie-lsp.wasm). Each Evie release has it as the asset
//! `evie-language-server_<version>.tar.gz`; this downloads the latest one and
//! runs it with the Node that Zed provides.
//!
//! To use a server built by hand instead, name it in Zed's settings:
//!
//! ```json
//! "lsp": { "evie": { "binary": { "arguments": ["/path/to/out/server.js", "--stdio"] } } }
//! ```

use std::{env, fs};

use zed_extension_api::{
    self as zed, settings::LspSettings, LanguageServerId, LanguageServerInstallationStatus, Result,
};

/// The repository whose releases carry the server
const REPOSITORY: &str = "hxkhan/evie";
/// An asset is named `evie-language-server_<version>.tar.gz`
const ASSET_PREFIX: &str = "evie-language-server_";
const ASSET_SUFFIX: &str = ".tar.gz";
/// A release is unpacked into `evie-language-server-<version>` in the
/// extension's working directory
const DIR_PREFIX: &str = "evie-language-server-";
const SERVER_FILE: &str = "server.js";

struct EvieExtension {
    /// The server.js found by an earlier call, so a restart of the server does
    /// not ask GitHub again
    server_path: Option<String>,
}

impl EvieExtension {
    /// Returns the path of server.js, downloading the latest release first
    /// when it is not here yet
    fn server_path(&mut self, id: &LanguageServerId) -> Result<String> {
        if let Some(path) = &self.server_path {
            if fs::metadata(path).is_ok_and(|stat| stat.is_file()) {
                return Ok(path.clone());
            }
        }

        zed::set_language_server_installation_status(
            id,
            &LanguageServerInstallationStatus::CheckingForUpdate,
        );
        let path = match self.latest(id) {
            Ok(path) => path,
            // offline, or GitHub refused: a server downloaded before still works
            Err(err) => downloaded().ok_or(err)?,
        };
        self.server_path = Some(path.clone());
        Ok(path)
    }

    /// Downloads the latest release's server unless it is already unpacked,
    /// and removes the older ones
    fn latest(&self, id: &LanguageServerId) -> Result<String> {
        let release = zed::latest_github_release(
            REPOSITORY,
            zed::GithubReleaseOptions {
                require_assets: true,
                pre_release: false,
            },
        )?;
        let asset = release
            .assets
            .iter()
            .find(|asset| {
                asset.name.starts_with(ASSET_PREFIX) && asset.name.ends_with(ASSET_SUFFIX)
            })
            .ok_or_else(|| {
                format!(
                    "Evie {} has no language server to download ({ASSET_PREFIX}*{ASSET_SUFFIX})",
                    release.version
                )
            })?;

        let dir = format!("{DIR_PREFIX}{}", release.version);
        let path = format!("{dir}/{SERVER_FILE}");
        if !fs::metadata(&path).is_ok_and(|stat| stat.is_file()) {
            zed::set_language_server_installation_status(
                id,
                &LanguageServerInstallationStatus::Downloading,
            );
            zed::download_file(
                &asset.download_url,
                &dir,
                zed::DownloadedFileType::GzipTar,
            )
            .map_err(|err| format!("downloading {}: {err}", asset.name))?;
            if !fs::metadata(&path).is_ok_and(|stat| stat.is_file()) {
                return Err(format!("{} holds no {SERVER_FILE}", asset.name));
            }
        }

        // keep only the release in use
        if let Ok(entries) = fs::read_dir(".") {
            for entry in entries.flatten() {
                let name = entry.file_name();
                let name = name.to_string_lossy();
                if name.starts_with(DIR_PREFIX) && name != dir.as_str() {
                    fs::remove_dir_all(entry.path()).ok();
                }
            }
        }
        Ok(path)
    }
}

/// Returns the server.js of a release unpacked earlier, the newest by name
fn downloaded() -> Option<String> {
    let mut found: Vec<String> = fs::read_dir(".")
        .ok()?
        .flatten()
        .map(|entry| entry.file_name().to_string_lossy().into_owned())
        .filter(|name| name.starts_with(DIR_PREFIX))
        .map(|name| format!("{name}/{SERVER_FILE}"))
        .filter(|path| fs::metadata(path).is_ok_and(|stat| stat.is_file()))
        .collect();
    found.sort();
    found.pop()
}

impl zed::Extension for EvieExtension {
    fn new() -> Self {
        Self { server_path: None }
    }

    fn language_server_command(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<zed::Command> {
        let binary = LspSettings::for_worktree(language_server_id.as_ref(), worktree)
            .ok()
            .and_then(|settings| settings.binary);
        let env = binary
            .as_ref()
            .and_then(|binary| binary.env.clone())
            .map(|env| env.into_iter().collect())
            .unwrap_or_default();

        // settings may name another program to run, the server's arguments, or both
        let command = match binary.as_ref().and_then(|binary| binary.path.clone()) {
            Some(path) => path,
            None => zed::node_binary_path()?,
        };
        let args = match binary.and_then(|binary| binary.arguments) {
            Some(args) => args,
            None => {
                let server = self.server_path(language_server_id)?;
                // Node needs the whole path; the working directory here is the extension's
                let server = env::current_dir()
                    .map_err(|err| err.to_string())?
                    .join(server)
                    .to_string_lossy()
                    .into_owned();
                vec![server, "--stdio".into()]
            }
        };

        Ok(zed::Command { command, args, env })
    }
}

zed::register_extension!(EvieExtension);
