import Markdown
import SwiftUI

struct OrderedListView: View {

  @Environment(\.orderedListStyle) private var style
  private let orderedList: OrderedList

  init(orderedList: OrderedList) {
    self.orderedList = orderedList
  }

  private var content: some View {
    Text(orderedList.format())
  }

  var body: some View {
    let configuration = OrderedListStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultOrderedListStyle: OrderedListStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol OrderedListStyle: DynamicProperty {

  typealias Configuration = OrderedListStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func orderedListStyle(_ style: some OrderedListStyle) -> some View {
    environment(\.orderedListStyle, style)
  }
}

extension Scene {

  public func orderedListStyle(_ style: some OrderedListStyle) -> some Scene {
    environment(\.orderedListStyle, style)
  }
}

// MARK: Configuration

public struct OrderedListStyleConfiguration {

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
  @Entry fileprivate var orderedListStyle: any OrderedListStyle = DefaultOrderedListStyle()
}

// MARK: Resolution

extension OrderedListStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedOrderedListStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedOrderedListStyle<Style: OrderedListStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
