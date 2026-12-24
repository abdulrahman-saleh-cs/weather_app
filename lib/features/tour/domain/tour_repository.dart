/// Remembers whether the walkthrough was already shown.
abstract class TourRepository {
  bool get seen;
  Future<void> markSeen();
}
