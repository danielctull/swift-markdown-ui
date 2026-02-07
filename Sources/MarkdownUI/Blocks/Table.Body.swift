import Markdown
import SwiftUI

struct TableBodyView: View {

  @Environment(\.tableBodyStyle) private var style
  private let tableBody: Markdown.Table.Body

  init(tableBody: Markdown.Table.Body) {
    self.tableBody = tableBody
  }

  private var content: some View {
    Text(tableBody.format())
  }

  var body: some View {
    let configuration = TableBodyStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultTableBodyStyle: TableBodyStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol TableBodyStyle: DynamicProperty {

  typealias Configuration = TableBodyStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func tableBodyStyle(_ style: some TableBodyStyle) -> some View {
    environment(\.tableBodyStyle, style)
  }
}

extension Scene {

  public func tableBodyStyle(_ style: some TableBodyStyle) -> some Scene {
    environment(\.tableBodyStyle, style)
  }
}

// MARK: Configuration

public struct TableBodyStyleConfiguration {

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
  @Entry fileprivate var tableBodyStyle: any TableBodyStyle = DefaultTableBodyStyle()
}

// MARK: Resolution

extension TableBodyStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedTableBodyStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedTableBodyStyle<Style: TableBodyStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
