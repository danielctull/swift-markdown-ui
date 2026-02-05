import Foundation
import Markdown
import Testing

@testable import MarkdownUI

@Suite("AttributedString+Markup")
struct AttributedStringMarkupTests {
  
  @Test func `plain text`() {
    #expect(AttributedString(parsing: "Hello world").textRuns == [
      Run("Hello world")
    ])
  }
  
  @Test func `strong (asterisks)`() {
    #expect(AttributedString(parsing: "**strong**").textRuns == [
      Run("strong", .stronglyEmphasized)
    ])
  }
  
  @Test func `strong (underscores)`() {
    #expect(AttributedString(parsing: "__strong__").textRuns == [
      Run("strong", .stronglyEmphasized)
    ])
  }
  
  @Test func `strong within sentence`() {
    #expect(AttributedString(parsing: "Hello **strong** world").textRuns == [
      Run("Hello "),
      Run("strong", .stronglyEmphasized),
      Run(" world"),
    ])
  }
  
  @Test func `emphasis (asterisks)`() {
    #expect(AttributedString(parsing: "*emphasis*").textRuns == [
      Run("emphasis", .emphasized)
    ])
  }
  
  @Test func `emphasis (underscores)`() {
    #expect(AttributedString(parsing: "_emphasis_").textRuns == [
      Run("emphasis", .emphasized)
    ])
  }
  
  @Test func `strong and emphasis (asterisks)`() {
    #expect(AttributedString(parsing: "***strong and emphasis***").textRuns == [
      Run("strong and emphasis", [.stronglyEmphasized, .emphasized])
    ])
  }
  
  @Test func `strong and emphasis (underscores)`() {
    #expect(AttributedString(parsing: "___strong and emphasis___").textRuns == [
      Run("strong and emphasis", [.stronglyEmphasized, .emphasized])
    ])
  }
  
  @Test func `strong and emphasis (mixed)`() {
    #expect(AttributedString(parsing: "__*strong and emphasis*__").textRuns == [
      Run("strong and emphasis", [.stronglyEmphasized, .emphasized])
    ])
  }
  
  @Test func `strong containing emphasis`() {
    #expect(AttributedString(parsing: "**strong *and emphasis* here**").textRuns == [
      Run("strong ", .stronglyEmphasized),
      Run("and emphasis", [.stronglyEmphasized, .emphasized]),
      Run(" here", .stronglyEmphasized),
    ])
  }
  
  @Test func `emphasis containing strong`() {
    #expect(AttributedString(parsing: "*emphasis **and strong** here*").textRuns == [
      Run("emphasis ", .emphasized),
      Run("and strong", [.stronglyEmphasized, .emphasized]),
      Run(" here", .emphasized),
    ])
  }
  
  @Test func `inline code`() {
    #expect(AttributedString(parsing: "`let x = 1 + 2`").textRuns == [
      Run("let x = 1 + 2", .code)
    ])
  }
  
  @Test func `inline code within sentence`() {
    #expect(AttributedString(parsing: "Use `print()` to debug").textRuns == [
      Run("Use "),
      Run("print()", .code),
      Run(" to debug"),
    ])
  }
  
  @Test("strikethrough") func strikethrough() {
    #expect(AttributedString(parsing: "~~deleted~~", options: .parseBlockDirectives).textRuns == [
      Run("deleted", .strikethrough)
    ])
  }
  
  @Test func `strikethrough within sentence`() {
    #expect(AttributedString(parsing: "This is ~~wrong~~ right", options: .parseBlockDirectives).textRuns == [
      Run("This is "),
      Run("wrong", .strikethrough),
      Run(" right"),
    ])
  }
  
  @Test("link") func link() {
    #expect(AttributedString(parsing: "[Example](https://example.com)").textRuns == [
      Run("Example", nil, URL(string: "https://example.com"))
    ])
  }
  
  @Test func `link with emphasis`() {
    #expect(AttributedString(parsing: "[*Bold Link*](https://example.com)").textRuns == [
      Run("Bold Link", .emphasized, URL(string: "https://example.com"))
    ])
  }
  
  @Test func `link without destination`() {
    #expect(AttributedString(parsing: "[Text]()").textRuns == [
      Run("Text", nil, nil)
    ])
  }
  
  @Test func `link within sentence`() {
    #expect(AttributedString(parsing: "Visit [our site](https://example.com) today").textRuns == [
      Run("Visit "),
      Run("our site", nil, URL(string: "https://example.com")),
      Run(" today"),
    ])
  }
  
  @Test func `soft break`() {
    #expect(AttributedString(parsing: "line one\nline two").textRuns == [
      Run("line one line two")
    ])
  }
  
  @Test func `line break`() {
    #expect(AttributedString(parsing: "line one  \nline two").textRuns == [
      Run("line one\nline two")
    ])
  }
  
  @Test func `inline HTML renders as raw text`() {
    #expect(AttributedString(parsing: "Hello <br> world").textRuns == [
      Run("Hello <br> world")
    ])
  }
  
  @Test func `image`() {
    #expect(AttributedString(parsing: "![Alt text](image.png)").textRuns == [
      Run("Alt text")
    ])
  }
  
  @Test func `image with empty alt text`() {
    #expect(AttributedString(parsing: "![](image.png)").textRuns == [])
  }
  
  @Test func `symbol link`() {
    #expect(AttributedString(parsing: "``MyClass``").textRuns == [
      Run("MyClass", .code)
    ])
  }
  
  @Test func `multiple paragraphs concatenate`() {
    #expect(AttributedString(parsing: "First.\n\nSecond.").textRuns == [
      Run("First.Second.")
    ])
  }
  
  @Test func `mixed inline styles`() {
    #expect(AttributedString(parsing: "Normal **strong** and *emphasis* and `code`").textRuns == [
      Run("Normal "),
      Run("strong", .stronglyEmphasized),
      Run(" and "),
      Run("emphasis", .emphasized),
      Run(" and "),
      Run("code", .code),
    ])
  }
  
  @Test func `empty document produces empty string`() {
    #expect(AttributedString(parsing: "").textRuns == [])
  }
  
  @Test func `deeply nested styles combine all intents`() {
    #expect(AttributedString(parsing: "**_nested_**").textRuns == [
      Run("nested", [.stronglyEmphasized, .emphasized])
    ])
  }
  
  @Test func `adjacent styled segments remain separate`() {
    #expect(AttributedString(parsing: "**strong***emphasis*").textRuns == [
      Run("strong", .stronglyEmphasized),
      Run("emphasis", .emphasized),
    ])
  }
  
  @Test func `triple nested styles`() {
    #expect(AttributedString(parsing: "**strong *emphasis ~~strike~~* end**", options: .parseBlockDirectives).textRuns == [
      Run("strong ", .stronglyEmphasized),
      Run("emphasis ", [.stronglyEmphasized, .emphasized]),
      Run("strike", [.stronglyEmphasized, .emphasized, .strikethrough]),
      Run(" end", .stronglyEmphasized),
    ])
  }
}

// MARK: - Test Helpers

extension AttributedString {
  fileprivate init(parsing string: String, options: ParseOptions = []) {
    self.init(markup: Document(parsing: string, options: options))
  }
  
  fileprivate var textRuns: [Run] {
    runs.map { run in
      Run(
        String(self[run.range].characters),
        run.inlinePresentationIntent,
        run.link
      )
    }
  }
}

private struct Run: Equatable {
  let string: String
  let url: URL?
  let intent: InlinePresentationIntent?
  
  init(_ string: String, _ intent: InlinePresentationIntent? = nil, _ url: URL? = nil) {
    self.string = string
    self.intent = intent
    self.url = url
  }
}
