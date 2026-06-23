// Copyright 2026 Anthropic PBC
// SPDX-License-Identifier: Apache-2.0

#if canImport(FoundationModels)
import ClaudeAPI
import Foundation
import FoundationModels
import Testing

@testable import ClaudeForFoundationModels

@Suite struct ErrorMapperTests {
  @available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *)
  private func mapped(
    _ kind: APIError.Kind,
    _ message: String = "boom",
    requestID: String? = nil
  )
    -> any Error
  {
    ErrorMapper.map(APIError(kind: kind, message: message, requestID: requestID))
  }

  @Test func `rate limit becomes rateLimited with no reset date`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard case LanguageModelError.rateLimited(let payload) = mapped(.rateLimit, "slow down") else {
      Issue.record("expected rateLimited")
      return
    }
    #expect(payload.resetDate == nil)
    #expect(payload.debugDescription.contains("slow down"))
  }

  @Test func `overloaded becomes rateLimited with no fabricated reset date`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard case LanguageModelError.rateLimited(let payload) = mapped(.overloaded) else {
      Issue.record("expected rateLimited")
      return
    }
    // The API doesn't say when capacity returns, so neither do we.
    #expect(payload.resetDate == nil)
  }

  @Test func `request too large becomes contextSizeExceeded`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard case LanguageModelError.contextSizeExceeded = mapped(.requestTooLarge) else {
      Issue.record("expected contextSizeExceeded")
      return
    }
  }

  @Test func `invalid request mentioning context becomes contextSizeExceeded`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard
      case LanguageModelError.contextSizeExceeded = mapped(
        .invalidRequest,
        "Context length exceeded"
      )
    else {
      Issue.record("expected contextSizeExceeded")
      return
    }
  }

  @Test func `plain invalid request passes through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    #expect((mapped(.invalidRequest, "missing field") as? APIError)?.kind == .invalidRequest)
  }

  @Test func `not found passes through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    #expect((mapped(.notFound) as? APIError)?.kind == .notFound)
  }

  @Test func `authentication becomes missingCredential`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard case ClaudeError.missingCredential = mapped(.authentication) else {
      Issue.record("expected missingCredential for auth")
      return
    }
  }

  @Test func `permission passes through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    // A valid credential without access is not a missing credential — keep
    // the API's own message so the developer sees what was denied.
    #expect((mapped(.permission) as? APIError)?.kind == .permission)
  }

  @Test func `generic api error passes through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    #expect((mapped(.api, "internal error") as? APIError)?.kind == .api)
  }

  @Test func `request id is folded into the debug description`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard
      case LanguageModelError.rateLimited(let payload) = mapped(
        .rateLimit,
        "slow",
        requestID: "req_9"
      )
    else {
      Issue.record("expected rateLimited")
      return
    }
    #expect(payload.debugDescription.contains("req_9"))
    #expect(payload.debugDescription.contains("slow"))
  }

  @Test func `URLError timeout becomes a LanguageModelError timeout`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard case LanguageModelError.timeout = ErrorMapper.map(URLError(.timedOut)) else {
      Issue.record("expected timeout")
      return
    }
  }

  @Test func `a non-timeout URLError passes through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    let original = URLError(.notConnectedToInternet)
    #expect((ErrorMapper.map(original) as? URLError)?.code == .notConnectedToInternet)
  }

  @Test func `an unrecognized API error kind passes through as the APIError`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    #expect((mapped(.other, "novel failure") as? APIError)?.kind == .other)
  }

  @Test func `image preparation failures map to unsupportedTranscriptContent`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    guard
      case LanguageModelError.unsupportedTranscriptContent(let payload) = ErrorMapper.map(
        ClaudeImage.Error.tooLarge(byteCount: 99)
      )
    else {
      Issue.record("expected unsupportedTranscriptContent")
      return
    }
    #expect(payload.debugDescription.contains("99"))
  }

  @Test func `unrecognized errors pass through unchanged`() {
    guard #available(iOS 27.0, macOS 27.0, visionOS 27.0, watchOS 27.0, *) else { return }
    struct Marker: Error {}
    #expect(ErrorMapper.map(Marker()) is Marker)
  }
}
#endif
