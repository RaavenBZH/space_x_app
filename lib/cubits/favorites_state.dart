part of 'favorites_cubit.dart';

class FavoritesState extends Equatable {
  final List<String> ids;
  const FavoritesState(this.ids);

  @override
  List<Object?> get props => [ids];
}
