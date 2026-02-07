import Markdown
import SwiftUI

struct CodeBlockView: View {

  @Environment(\.codeBlockStyle) private var style
  private let codeBlock: CodeBlock

  init(codeBlock: CodeBlock) {
    self.codeBlock = codeBlock
  }

  private var content: some View {
    // The last character of a code block appears to be a new line.
    var string = AttributedString(codeBlock.code.dropLast())
    string.inlinePresentationIntent = .code
    return Text(string)
  }

  var body: some View {
    let configuration = CodeBlockStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultCodeBlockStyle: CodeBlockStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol CodeBlockStyle: DynamicProperty {

  typealias Configuration = CodeBlockStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func codeBlockStyle(_ style: some CodeBlockStyle) -> some View {
    environment(\.codeBlockStyle, style)
  }
}

extension Scene {

  public func codeBlockStyle(_ style: some CodeBlockStyle) -> some Scene {
    environment(\.codeBlockStyle, style)
  }
}

// MARK: Configuration

public struct CodeBlockStyleConfiguration {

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
  @Entry fileprivate var codeBlockStyle: any CodeBlockStyle = DefaultCodeBlockStyle()
}

// MARK: Resolution

extension CodeBlockStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedCodeBlockStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedCodeBlockStyle<Style: CodeBlockStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
