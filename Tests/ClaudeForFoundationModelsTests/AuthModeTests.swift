// Copyright 2026 Anthropic PBC
// SPDX-License-Identifier: Apache-2.0

#if canImport(FoundationModels)
import Foundation
import Testing

@testable import ClaudeForFoundationModels

@Suite struct AuthModeTests {
  @Test func `proxied modes differ by their headers`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    #expect(AuthMode.proxied(headers: ["a": "1"]) == AuthMode.proxied(headers: ["a": "1"]))
    #expect(AuthMode.proxied(headers: ["a": "1"]) != AuthMode.proxied(headers: ["a": "2"]))
    #expect(AuthMode.proxied(headers: [:]) != AuthMode.apiKey("k"))
  }

  @Test func `appAttest identity is the client id`() {
    #expect(AuthMode.appAttest(clientID: "a") == AuthMode.appAttest(clientID: "a"))
    #expect(AuthMode.appAttest(clientID: "a") != AuthMode.appAttest(clientID: "b"))
  }

  /// Proxy headers must participate in the executor cache key, so two models
  /// that differ only by their proxy headers get distinct cached executors.
  @Test func `proxy headers drive the executor configuration identity`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    func config(_ auth: AuthMode) -> ClaudeExecutor.Configuration {
      .init(
        model: .sonnet4_6,
        baseURL: ClaudeLanguageModel.defaultBaseURL,
        authMode: auth,
        timeout: 60
      )
    }
    #expect(config(.proxied(headers: ["a": "1"])) == config(.proxied(headers: ["a": "1"])))
    #expect(config(.proxied(headers: ["a": "1"])) != config(.proxied(headers: ["a": "2"])))
  }
}
#endif
