
enum StatusType {
  active,
  pending,
  finished,
  cancelled,
}

class StatusViewModel {
  final String text;
  final StatusType type;

  const StatusViewModel({
    required this.text,
    this.type = StatusType.pending,
  });
}
