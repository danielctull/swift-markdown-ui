import Markdown
import SwiftUI

struct ListItemView: View {

  @Environment(\.listItemStyle) private var style
  private let listItem: ListItem

  init(listItem: ListItem) {
    self.listItem = listItem
  }

  private var content: some View {
    Text(listItem.format())
  }

  var body: some View {
    let configuration = ListItemStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultListItemStyle: ListItemStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol ListItemStyle: DynamicProperty {

  typealias Configuration = ListItemStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func listItemStyle(_ style: some ListItemStyle) -> some View {
    environment(\.listItemStyle, style)
  }
}

extension Scene {

  public func listItemStyle(_ style: some ListItemStyle) -> some Scene {
    environment(\.listItemStyle, style)
  }
}

// MARK: Configuration

public struct ListItemStyleConfiguration {

  public struct Content: View {
    fileprivate let base: AnyView
    public var body: some View { base }
  }

  public let content: Content

  @MainActor
  fileprivate init(content: some View) {
    self.content = Content(base: AnyView(content))
  }
}

// MARK: Environment

extension EnvironmentValues {
  @Entry fileprivate var listItemStyle: any ListItemStyle = DefaultListItemStyle()
}

// MARK: Resolution

extension ListItemStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedListItemStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedListItemStyle<Style: ListItemStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
