import Markdown
import SwiftUI

struct TableRowView: View {

  @Environment(\.tableRowStyle) private var style
  private let tableRow: Markdown.Table.Row

  init(tableRow: Markdown.Table.Row) {
    self.tableRow = tableRow
  }

  private var content: some View {
    Text(tableRow.format())
  }

  var body: some View {
    let configuration = TableRowStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultTableRowStyle: TableRowStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol TableRowStyle: DynamicProperty {

  typealias Configuration = TableRowStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func tableRowStyle(_ style: some TableRowStyle) -> some View {
    environment(\.tableRowStyle, style)
  }
}

extension Scene {

  public func tableRowStyle(_ style: some TableRowStyle) -> some Scene {
    environment(\.tableRowStyle, style)
  }
}

// MARK: Configuration

public struct TableRowStyleConfiguration {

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
  @Entry fileprivate var tableRowStyle: any TableRowStyle = DefaultTableRowStyle()
}

// MARK: Resolution

extension TableRowStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedTableRowStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedTableRowStyle<Style: TableRowStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
