import ArgumentParser

@main
struct NimbusProxyCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "nimbusproxy",
        abstract: "Translate a SteelSeries Nimbus gamepad into keyboard input.",
        version: "1.0.0",
        subcommands: [
            RunCommand.self,
            ListCommand.self
        ],
        defaultSubcommand: RunCommand.self
    )
}
