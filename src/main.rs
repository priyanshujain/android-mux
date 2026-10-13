mod commands;

use clap::{Parser, Subcommand};
use tracing_subscriber::EnvFilter;

#[derive(Parser)]
#[command(name = "android-mux")]
#[command(about = "Share the clipboard with, or mirror, a connected Android device")]
#[command(version)]
struct Cli {
    #[command(subcommand)]
    command: Command,

    /// Increase verbosity (-v, -vv, -vvv)
    #[arg(short, long, action = clap::ArgAction::Count, global = true)]
    verbose: u8,
}

#[derive(Subcommand)]
enum Command {
    /// Show connected devices and which one commands would target
    List,

    /// Bridge the device clipboard to the Mac, no window (Ctrl-C to stop)
    Clip {
        /// Target a specific serial from `android-mux list`
        #[arg(short, long)]
        device: Option<String>,
    },

    /// Mirror the screen, which also syncs the clipboard both ways (Ctrl-C to stop)
    Mirror {
        /// Target a specific serial from `android-mux list`
        #[arg(short, long)]
        device: Option<String>,
    },

    /// Type the Mac clipboard into the focused field on the device
    Paste {
        /// Target a specific serial from `android-mux list`
        #[arg(short, long)]
        device: Option<String>,

        /// Text to type instead of the clipboard contents
        text: Option<String>,
    },
}

fn main() -> anyhow::Result<()> {
    let cli = Cli::parse();

    let filter = match cli.verbose {
        0 => "warn",
        1 => "info",
        2 => "debug",
        _ => "trace",
    };
    tracing_subscriber::fmt()
        .with_env_filter(EnvFilter::new(filter))
        .without_time()
        .init();

    match cli.command {
        Command::List => commands::list(),
        Command::Clip { device } => commands::clip(device),
        Command::Mirror { device } => commands::mirror(device),
        Command::Paste { device, text } => commands::paste(device, text),
    }
}
