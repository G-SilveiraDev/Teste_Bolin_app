
import '../components/status/status_component.dart';
import '../view_model/status_view_model.dart';

class StatusFactory {
  static StatusComponent create({
    required String text,
    StatusType type = StatusType.pending,
  }) {
    return StatusComponent(
      viewModel: StatusViewModel(
        text: text,
        type: type,
      ),
    );
  }

  static StatusComponent active() {
    return create(
      text: 'Em andamento',
      type: StatusType.active,
    );
  }

  static StatusComponent pending() {
    return create(
      text: 'Pendente',
      type: StatusType.pending,
    );
  }

  static StatusComponent finished() {
    return create(
      text: 'Encerrado',
      type: StatusType.finished,
    );
  }

  static StatusComponent cancelled() {
    return create(
      text: 'Cancelado',
      type: StatusType.cancelled,
    );
  }
}
