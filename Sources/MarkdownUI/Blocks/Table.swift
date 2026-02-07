import Markdown
import SwiftUI

struct TableView: View {

  @Environment(\.tableStyle) private var style
  private let table: Markdown.Table

  init(table: Markdown.Table) {
    self.table = table
  }

  private var content: some View {
    Text(table.format())
  }

  var body: some View {
    let configuration = TableStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultTableStyle: TableStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol TableStyle: DynamicProperty {

  typealias Configuration = TableStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func tableStyle(_ style: some TableStyle) -> some View {
    environment(\.tableStyle, style)
  }
}

extension Scene {

  public func tableStyle(_ style: some TableStyle) -> some Scene {
    environment(\.tableStyle, style)
  }
}

// MARK: Configuration

public struct TableStyleConfiguration {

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
  @Entry fileprivate var tableStyle: any TableStyle = DefaultTableStyle()
}

// MARK: Resolution

extension TableStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedTableStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedTableStyle<Style: TableStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
