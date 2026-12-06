import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triply/core/services/profile_self_heal_service.dart';
import 'package:triply/features/common/auth/cubit/auth_cubit.dart';
import 'package:triply/features/common/auth/data/auth_repository.dart';
import 'package:triply/features/tourist/community/cubit/community_cubit.dart';
import 'package:triply/features/tourist/community/cubit/community_stories_cubit.dart';
import 'package:triply/features/tourist/community/cubit/publish_content_cubit.dart';
import 'package:triply/features/tourist/community/data/community_posts_repository.dart';
import 'package:triply/features/tourist/community/data/community_stories_repository.dart';
import 'package:triply/features/tourist/community/model/community_post.dart';
import 'package:triply/features/tourist/community/model/community_story.dart';
import 'package:triply/features/tourist/community/view/community_view.dart';

void main() {
  testWidgets('renders the posts feed when Guest Stories are denied', (
    tester,
  ) async {
    final postsRepository = _GuestCommunityPostsRepository();
    final storiesRepository = _DeniedCommunityStoriesRepository();
    final authCubit = AuthCubit(
      authRepository: _FakeAuthRepository(),
      profileHeal: ProfileSelfHealService(),
    );
    final postsCubit = CommunityPostsCubit(postsRepository: postsRepository);
    final storiesCubit = CommunityStoriesCubit(
      storiesRepository: storiesRepository,
    );
    final publishCubit = PublishContentCubit(
      postsRepository: postsRepository,
      storiesRepository: storiesRepository,
    );
    addTearDown(authCubit.close);
    addTearDown(postsCubit.close);
    addTearDown(publishCubit.close);

    try {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: postsCubit),
            BlocProvider.value(value: storiesCubit),
            BlocProvider.value(value: publishCubit),
          ],
          child: const MaterialApp(home: CommunityScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('No posts yet'), findsOneWidget);
      expect(
        find.text('Unable to load data. Please try again.'),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(storiesCubit.close);
    }
  });

  testWidgets('shows a shared feed error only once when both feeds fail', (
    tester,
  ) async {
    final postsRepository = _PostsThenDeniedRepository();
    final storiesRepository = _DeniedCommunityStoriesRepository();
    final authCubit = AuthCubit(
      authRepository: _FakeAuthRepository(),
      profileHeal: ProfileSelfHealService(),
    );
    final postsCubit = CommunityPostsCubit(postsRepository: postsRepository);
    final storiesCubit = CommunityStoriesCubit(
      storiesRepository: storiesRepository,
    );
    final publishCubit = PublishContentCubit(
      postsRepository: postsRepository,
      storiesRepository: storiesRepository,
    );
    addTearDown(authCubit.close);
    addTearDown(postsCubit.close);
    addTearDown(publishCubit.close);

    try {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: postsCubit),
            BlocProvider.value(value: storiesCubit),
            BlocProvider.value(value: publishCubit),
          ],
          child: const MaterialApp(home: CommunityScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('No posts yet'), findsNothing);
      expect(
        find.text('Unable to load data. Please try again.'),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(storiesCubit.close);
    }
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GuestCommunityPostsRepository implements CommunityPostsRepository {
  @override
  Stream<List<CommunityPost>> watchPosts() => Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PostsThenDeniedRepository implements CommunityPostsRepository {
  @override
  Stream<List<CommunityPost>> watchPosts() async* {
    yield const [];
    throw Exception('permission-denied');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DeniedCommunityStoriesRepository implements CommunityStoriesRepository {
  @override
  Stream<List<CommunityStory>> watchStories() =>
      Stream<List<CommunityStory>>.error(Exception('permission-denied'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
