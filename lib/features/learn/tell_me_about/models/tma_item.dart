import '../../../../shared/three_step_response.dart';

/// One entry in the Tell Me About chat history. Sealed so the screen's
/// `switch` over item types is exhaustive (a new type forces a UI branch).
sealed class TmaItem {
  const TmaItem();
}

/// A photo Amber captured. [path] is the file path returned by the
/// camera (image_picker). The bubble shows the real image; the gradient
/// box is only a fallback if the file is missing/undecodable.
class PhotoItem extends TmaItem {
  const PhotoItem(this.path);

  final String path;
}

/// The transcribed voice question (dummy text until ASR is wired).
class QuestionItem extends TmaItem {
  const QuestionItem(this.text);

  final String text;
}

/// Transient "Saathi is thinking…" bubble, removed when the answer lands.
class ThinkingItem extends TmaItem {
  const ThinkingItem();
}

/// The 3-step answer. Reuses the app-wide canonical answer shape.
class AnswerItem extends TmaItem {
  const AnswerItem(this.response);

  final ThreeStepResponse response;
}
