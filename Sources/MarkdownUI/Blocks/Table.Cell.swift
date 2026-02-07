import Markdown
import SwiftUI

struct TableCellView: View {

  @Environment(\.tableCellStyle) private var style
  private let tableCell: Markdown.Table.Cell

  init(tableCell: Markdown.Table.Cell) {
    self.tableCell = tableCell
  }

  private var content: some View {
    Text(tableCell.format())
  }

  var body: some View {
    let configuration = TableCellStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultTableCellStyle: TableCellStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol TableCellStyle: DynamicProperty {

  typealias Configuration = TableCellStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func tableCellStyle(_ style: some TableCellStyle) -> some View {
    environment(\.tableCellStyle, style)
  }
}

extension Scene {

  public func tableCellStyle(_ style: some TableCellStyle) -> some Scene {
    environment(\.tableCellStyle, style)
  }
}

// MARK: Configuration

public struct TableCellStyleConfiguration {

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
  @Entry fileprivate var tableCellStyle: any TableCellStyle = DefaultTableCellStyle()
}

// MARK: Resolution

extension TableCellStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedTableCellStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedTableCellStyle<Style: TableCellStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
