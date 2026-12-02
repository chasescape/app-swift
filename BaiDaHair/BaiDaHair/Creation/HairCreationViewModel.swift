import UIKit

/// State and submission rules shared by the creation sheet and standalone options page.
final class HairCreationViewModel {
  enum SubmissionError: Error {
    case membershipUnavailable
    case missingPhoto
    case templateUnavailable
    case serviceUnavailable
    case alreadySubmitting
  }

  let draft: CreationDraft
  private var submitting = false

  init(draft: CreationDraft) {
    self.draft = draft
  }

  var hasSelection: Bool { draft.photo != nil || draft.sourceResult != nil }
  var canSubmit: Bool { hasSelection && (!draft.video || draft.videoTemplate != nil) }

  func selectPhoto(_ photo: InputPhoto) {
    draft.photo = photo
    HairStore.shared.usePhoto(photo)
  }

  func addPhoto(_ image: UIImage) throws {
    draft.photo = try HairStore.shared.addPhoto(image)
  }

  func deletePhoto(_ id: String) {
    if draft.photo?.id == id { draft.photo = nil }
    HairStore.shared.deletePhoto(id)
  }

  func submit() async -> Result<UUID, SubmissionError> {
    guard !submitting else { return .failure(.alreadySubmitting) }
    submitting = true
    defer { submitting = false }
    guard draft.photo?.image != nil || draft.sourceResult != nil else {
      return .failure(.missingPhoto)
    }
    if draft.video && draft.videoTemplate == nil { return .failure(.templateUnavailable) }
    guard let member = await HairSDKService.shared.refreshCreationMembership() else {
      return .failure(.serviceUnavailable)
    }
    guard member, HairStore.shared.entitled else { return .failure(.membershipUnavailable) }
    return .success(HairStore.shared.submit(draft))
  }

  /// Called by the real generation flow before submitting an AI request.
  func uploadSelectedPhoto() async throws -> HairUploadedPhoto {
    guard let photo = draft.photo else { throw HairPhotoUploadError.localPhotoRequired }
    return try await HairPhotoUploadService.shared.upload(photo)
  }
}
