import Markdown
import SwiftUI

struct UnorderedListView: View {

  @Environment(\.unorderedListStyle) private var style
  private let unorderedList: UnorderedList

  init(unorderedList: UnorderedList) {
    self.unorderedList = unorderedList
  }

  private var content: some View {
    Text(unorderedList.format())
  }

  var body: some View {
    let configuration = UnorderedListStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultUnorderedListStyle: UnorderedListStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol UnorderedListStyle: DynamicProperty {

  typealias Configuration = UnorderedListStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func unorderedListStyle(_ style: some UnorderedListStyle) -> some View {
    environment(\.unorderedListStyle, style)
  }
}

extension Scene {

  public func unorderedListStyle(_ style: some UnorderedListStyle) -> some Scene {
    environment(\.unorderedListStyle, style)
  }
}

// MARK: Configuration

public struct UnorderedListStyleConfiguration {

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
  @Entry fileprivate var unorderedListStyle: any UnorderedListStyle = DefaultUnorderedListStyle()
}

// MARK: Resolution

extension UnorderedListStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedUnorderedListStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedUnorderedListStyle<Style: UnorderedListStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
