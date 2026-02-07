import AppKit

extension NSMenu {
  
  static var markdownViewer: NSMenu {
    
    let name = ProcessInfo.processInfo.processName
    
    let app = NSMenuItem()
    app.submenu = NSMenu()
    app.submenu?.items = [
      NSMenuItem(title: "Quit \(name)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"),
    ]
    
    let edit = NSMenuItem()
    edit.submenu = NSMenu(title: "Edit")
    edit.submenu?.items = [
      NSMenuItem(title: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c"),
      NSMenuItem.separator(),
      NSMenuItem(title: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a"),
    ]
    
    let window = NSMenuItem()
    window.submenu = NSMenu(title: "Window")
    window.submenu?.items = [
      NSMenuItem(title: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"),
    ]
    
    let menu = NSMenu(title: "Main Menu")
    menu.items = [app, edit, window]
    return menu
  }
}
