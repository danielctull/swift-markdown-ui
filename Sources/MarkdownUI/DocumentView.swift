import Markdown
import SwiftUI

public struct DocumentView: View {

  @Environment(\.documentStyle) private var style
  private let document: Document

  private var content: some View {
    BlockContainerView(container: document)
  }

  public init(document: Document) {
    self.document = document
  }

  public var body: some View {
    let configuration = DocumentStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultDocumentStyle: DocumentStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol DocumentStyle: DynamicProperty {

  typealias Configuration = DocumentStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func documentStyle(_ style: some DocumentStyle) -> some View {
    environment(\.documentStyle, style)
  }
}

extension Scene {

  public func documentStyle(_ style: some DocumentStyle) -> some Scene {
    environment(\.documentStyle, style)
  }
}

// MARK: Configuration

public struct DocumentStyleConfiguration {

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
  @Entry fileprivate var documentStyle: any DocumentStyle = DefaultDocumentStyle()
}

// MARK: Resolution

extension DocumentStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedDocumentStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedDocumentStyle<Style: DocumentStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
