import Markdown
import SwiftUI

struct TableHeadView: View {

  @Environment(\.tableHeadStyle) private var style
  private let tableHead: Markdown.Table.Head

  init(tableHead: Markdown.Table.Head) {
    self.tableHead = tableHead
  }

  private var content: some View {
    Text(tableHead.format())
  }

  var body: some View {
    let configuration = TableHeadStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultTableHeadStyle: TableHeadStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol TableHeadStyle: DynamicProperty {

  typealias Configuration = TableHeadStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func tableHeadStyle(_ style: some TableHeadStyle) -> some View {
    environment(\.tableHeadStyle, style)
  }
}

extension Scene {

  public func tableHeadStyle(_ style: some TableHeadStyle) -> some Scene {
    environment(\.tableHeadStyle, style)
  }
}

// MARK: Configuration

public struct TableHeadStyleConfiguration {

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
  @Entry fileprivate var tableHeadStyle: any TableHeadStyle = DefaultTableHeadStyle()
}

// MARK: Resolution

extension TableHeadStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedTableHeadStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedTableHeadStyle<Style: TableHeadStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
