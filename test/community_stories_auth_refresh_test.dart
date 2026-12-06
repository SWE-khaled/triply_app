import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:triply/features/tourist/community/cubit/community_stories_cubit.dart';
import 'package:triply/features/tourist/community/cubit/community_stories_state.dart';
import 'package:triply/features/tourist/community/data/community_stories_repository.dart';
import 'package:triply/features/tourist/community/model/community_story.dart';

void main() {
  test(
    'clears personal story state when the account changes to Guest',
    () async {
      final repository = _RecordingStoriesRepository();
      final cubit = CommunityStoriesCubit(storiesRepository: repository);
      addTearDown(cubit.close);
      addTearDown(repository.close);

      cubit.setAccount('account-a');
      repository.controllers.last.add([_story('account-a', isMine: true)]);
      expect(cubit.hasStoryFor('account-a'), isTrue);

      cubit.setAccount(null);

      expect(cubit.state, isA<CommunityStoriesLoading>());
      expect(cubit.myStories, isEmpty);
      expect(cubit.hasStoryFor(null), isFalse);
      expect(repository.watchCount, 3);

      repository.controllers.last.add([_story('account-a', isMine: false)]);
      expect(cubit.userRings.single.authorId, 'account-a');
      expect(cubit.hasStoryFor(null), isFalse);
    },
  );

  test('personal indicator only matches the signed-in account owner', () async {
    final repository = _RecordingStoriesRepository();
    final cubit = CommunityStoriesCubit(storiesRepository: repository);
    addTearDown(cubit.close);
    addTearDown(repository.close);

    repository.controllers.first.add([_story('account-a', isMine: true)]);

    expect(cubit.hasStoryFor('account-a'), isTrue);
    expect(cubit.hasStoryFor('account-b'), isFalse);
    expect(cubit.hasStoryFor(''), isFalse);
    expect(cubit.hasStoryFor(null), isFalse);
  });
}

class _RecordingStoriesRepository implements CommunityStoriesRepository {
  final List<StreamController<List<CommunityStory>>> controllers = [];

  int get watchCount => controllers.length;

  @override
  Stream<List<CommunityStory>> watchStories() {
    final controller = StreamController<List<CommunityStory>>.broadcast(
      sync: true,
    );
    controllers.add(controller);
    return controller.stream;
  }

  @override
  Future<CommunityStory> createStory(image) => throw UnimplementedError();

  @override
  Future<void> deleteStory(CommunityStory story) => throw UnimplementedError();

  Future<void> close() async {
    for (final controller in controllers) {
      await controller.close();
    }
  }
}

CommunityStory _story(String authorId, {required bool isMine}) =>
    CommunityStory(
      id: 'story-$authorId',
      authorId: authorId,
      authorName: authorId,
      imageUrl: 'https://example.test/story.jpg',
      createdAt: DateTime.now(),
      isMine: isMine,
    );
