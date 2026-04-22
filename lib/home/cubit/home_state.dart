part of 'home_cubit.dart';

@immutable
sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeReady extends HomeState {
  const HomeReady(this.surfaceId);

  final String surfaceId;

  @override
  bool operator ==(Object other) =>
      other is HomeReady && other.surfaceId == surfaceId;

  @override
  int get hashCode => surfaceId.hashCode;
}

final class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      other is HomeError && other.message == message;

  @override
  int get hashCode => message.hashCode;
}
