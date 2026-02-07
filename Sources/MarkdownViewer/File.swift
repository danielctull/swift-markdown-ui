import ArgumentParser
import Foundation
import Markdown
import SwiftUI

struct File: ExpressibleByArgument {

  let url: URL
  let document: Document

  init?(argument: String) {
    guard let directory = Process().currentDirectoryURL else { return nil }
    url = URL(fileURLWithPath: argument, relativeTo: directory)
    guard let document = try? Document(parsing: url) else { return nil }
    self.document = document
  }
}
