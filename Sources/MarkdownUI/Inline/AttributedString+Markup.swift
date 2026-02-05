import Markdown
import SwiftUI

extension AttributedString {

  /// Creates an `AttributedString` from inline markup elements.
  public init(markup: any Markup) {
    var visitor = InlineMarkupVisitor()
    self = visitor.visit(markup)
  }
}

// MARK: - Visitor

private struct InlineMarkupVisitor: MarkupVisitor {

  mutating func defaultVisit(_ markup: any Markup) -> AttributedString {
    markup.children.reduce(into: AttributedString()) { result, child in
      result.append(visit(child))
    }
  }

  mutating func visitText(_ text: Markdown.Text) -> AttributedString {
    AttributedString(text.string)
  }

  mutating func visitStrong(_ strong: Strong) -> AttributedString {
    defaultVisit(strong).addingPresentationIntent(.stronglyEmphasized)
  }

  mutating func visitEmphasis(_ emphasis: Emphasis) -> AttributedString {
    defaultVisit(emphasis).addingPresentationIntent(.emphasized)
  }

  mutating func visitInlineCode(_ inlineCode: InlineCode) -> AttributedString {
    var result = AttributedString(inlineCode.code)
    result.inlinePresentationIntent = .code
    return result
  }

  mutating func visitLink(_ link: Markdown.Link) -> AttributedString {
    var result = defaultVisit(link)
    if let destination = link.destination, let url = URL(string: destination) {
      result.link = url
    }
    return result
  }

  mutating func visitSoftBreak(_ softBreak: SoftBreak) -> AttributedString {
    AttributedString(" ")
  }

  mutating func visitLineBreak(_ lineBreak: LineBreak) -> AttributedString {
    AttributedString("\n")
  }

  mutating func visitStrikethrough(_ strikethrough: Strikethrough) -> AttributedString {
    defaultVisit(strikethrough)
      .addingPresentationIntent(.strikethrough)
  }

  mutating func visitInlineHTML(_ inlineHTML: InlineHTML) -> AttributedString {
    AttributedString(inlineHTML.rawHTML)
  }

  mutating func visitImage(_ image: Markdown.Image) -> AttributedString {
    // Images can't be rendered as Text; show alt text
    AttributedString(image.plainText)
  }

  mutating func visitSymbolLink(_ symbolLink: SymbolLink) -> AttributedString {
    var result = AttributedString(symbolLink.destination ?? "")
    result.inlinePresentationIntent = .code
    return result
  }

  mutating func visitInlineAttributes(_ attributes: InlineAttributes) -> AttributedString {
    defaultVisit(attributes)
  }
}

extension AttributedString {
  /// Merges an `InlinePresentationIntent` into each run, preserving existing intents.
  fileprivate func addingPresentationIntent(
    _ intent: InlinePresentationIntent
  ) -> AttributedString {
    transformingAttributes(\.inlinePresentationIntent) { attr in
      attr.value = (attr.value ?? []).union(intent)
    }
  }
}
