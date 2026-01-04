import Foundation
import ColonyCore

@main
struct ColonyGTK {
    static func main() async {
        print("Colony GTK Tray App starting...")
        
        // Parse command line arguments
        let args = CommandLine.arguments
        
        if args.count > 1 {
            // Handle CLI arguments (for tray app commands)
            await handleCommand(args)
        } else {
            // Start tray icon
            await startTrayApp()
        }
    }
    
    static func handleCommand(_ args: [String]) async {
        guard args.count > 1 else { return }
        
        switch args[1] {
        case "status":
            print("Checking status...")
            // TODO: Query daemon via IPC
            
        case "connect":
            print("Connecting...")
            // TODO: Send connect command to daemon
            
        case "disconnect":
            print("Disconnecting...")
            // TODO: Send disconnect command to daemon
            
        case "quit":
            print("Quitting...")
            exit(0)
            
        default:
            print("Unknown command: \(args[1])")
            print("Usage: colony-gtk [status|connect|disconnect|quit]")
        }
    }
    
    static func startTrayApp() async {
        let tray = TrayIcon()
        await tray.run()
    }
}
