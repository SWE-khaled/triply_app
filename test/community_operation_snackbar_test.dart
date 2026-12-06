import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:triply/core/services/profile_self_heal_service.dart';
import 'package:triply/core/widgets/circle_icon_button.dart';
import 'package:triply/features/common/auth/cubit/auth_cubit.dart';
import 'package:triply/features/common/auth/data/auth_repository.dart';
import 'package:triply/features/tourist/community/cubit/community_cubit.dart';
import 'package:triply/features/tourist/community/cubit/community_stories_cubit.dart';
import 'package:triply/features/tourist/community/cubit/post_actions_cubit.dart';
import 'package:triply/features/tourist/community/cubit/publish_content_cubit.dart';
import 'package:triply/features/tourist/community/cubit/story_actions_cubit.dart';
import 'package:triply/features/tourist/community/data/community_posts_repository.dart';
import 'package:triply/features/tourist/community/data/community_stories_repository.dart';
import 'package:triply/features/tourist/community/model/community_post.dart';
import 'package:triply/features/tourist/community/model/community_story.dart';
import 'package:triply/features/tourist/community/view/community_view.dart';
import 'package:triply/features/tourist/community/view/share_composer_view.dart';
import 'package:triply/features/tourist/community/view/story_viewer_view.dart';
import 'package:triply/features/tourist/community/widget/post_card.dart';

void main() {
  testWidgets(
    'publishing from the top Community route shows one styled confirmation',
    (tester) async {
      final postsRepository = _CommunityPostsFake();
      final storiesRepository = _CommunityStoriesFake();
      final authCubit = _signedInAuthCubit();
      final postsCubit = CommunityPostsCubit(postsRepository: postsRepository);
      final storiesCubit = CommunityStoriesCubit(
        storiesRepository: storiesRepository,
      );
      final publishCubit = PublishContentCubit(
        postsRepository: postsRepository,
        storiesRepository: storiesRepository,
      );
      final navigatorKey = GlobalKey<NavigatorState>();

      addTearDown(authCubit.close);
      addTearDown(postsCubit.close);
      addTearDown(storiesCubit.close);
      addTearDown(publishCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: postsCubit),
            BlocProvider.value(value: storiesCubit),
            BlocProvider.value(value: publishCubit),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: const CommunityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      navigatorKey.currentState!.push<void>(
        MaterialPageRoute<void>(builder: (_) => const CommunityScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CircleIconButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Test post body');
      await tester.tap(find.text('Share Post'));
      await tester.pumpAndSettle();
      await tester.pump();

      expect(find.text('Posted!'), findsOneWidget);
      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.behavior, SnackBarBehavior.floating);
      expect(snackBar.duration, const Duration(seconds: 2));

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Posted!'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(storiesCubit.close);
    },
  );

  testWidgets('publishing a Story shows one styled confirmation', (
    tester,
  ) async {
    final postsRepository = _CommunityPostsFake();
    final storiesRepository = _CommunityStoriesFake();
    final authCubit = _signedInAuthCubit();
    final postsCubit = CommunityPostsCubit(postsRepository: postsRepository);
    final storiesCubit = CommunityStoriesCubit(
      storiesRepository: storiesRepository,
    );
    final publishCubit = PublishContentCubit(
      postsRepository: postsRepository,
      storiesRepository: storiesRepository,
    );
    final navigatorKey = GlobalKey<NavigatorState>();

    addTearDown(authCubit.close);
    addTearDown(postsCubit.close);
    addTearDown(publishCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: postsCubit),
          BlocProvider.value(value: storiesCubit),
          BlocProvider.value(value: publishCubit),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: const CommunityScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(builder: (_) => const CommunityScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CircleIconButton));
    await tester.pumpAndSettle();

    navigatorKey.currentState!.pop<ComposerResult>(
      ComposerResult(isStory: true, image: XFile('story.png')),
    );
    await tester.pumpAndSettle();
    await tester.pump();

    expect(find.text('Posted!'), findsOneWidget);
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.behavior, SnackBarBehavior.floating);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(storiesCubit.close);
  });

  testWidgets('a publish failure still displays its error message', (
    tester,
  ) async {
    final postsRepository = _CommunityPostsFake(failCreatePost: true);
    final storiesRepository = _CommunityStoriesFake();
    final authCubit = _signedInAuthCubit();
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
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CircleIconButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Post that will fail');
    await tester.tap(find.text('Share Post'));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(find.text('Post upload failed'), findsOneWidget);
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).behavior,
      SnackBarBehavior.floating,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(storiesCubit.close);
  });

  testWidgets('deleting a post shows the shared styled confirmation', (
    tester,
  ) async {
    final authCubit = _signedInAuthCubit();
    final actionsCubit = PostActionsCubit(
      post: _post(),
      postsRepository: _CommunityPostsFake(),
    );
    addTearDown(authCubit.close);
    addTearDown(actionsCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: actionsCubit),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: PostCard(post: _post(), onComments: () {}, onShare: () {}),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Deleted!'), findsOneWidget);
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.behavior, SnackBarBehavior.floating);
  });

  testWidgets('deleting a Story shows the shared styled confirmation', (
    tester,
  ) async {
    final authCubit = _signedInAuthCubit();
    final stories = [_story('story-1'), _story('story-2')];
    final actionsCubit = StoryActionsCubit(
      stories: stories,
      storiesRepository: _CommunityStoriesFake(),
    );
    addTearDown(authCubit.close);
    addTearDown(actionsCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: actionsCubit),
        ],
        child: MaterialApp(home: StoryViewerScreen(stories: stories)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Deleted!'), findsOneWidget);
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.behavior, SnackBarBehavior.floating);
  });
}

AuthCubit _signedInAuthCubit() {
  final cubit = AuthCubit(
    authRepository: _AuthRepositoryFake(),
    profileHeal: ProfileSelfHealService(),
  );
  cubit.emit(AuthSuccess(user: _UserFake()));
  return cubit;
}

CommunityPost _post() => CommunityPost(
  id: 'post-1',
  authorId: 'test-user',
  authorName: 'Test user',
  authorAvatarUrl: '',
  location: '',
  text: 'Post content',
  likesCount: 0,
  commentsCount: 0,
  isMine: true,
);

CommunityStory _story(String id) => CommunityStory(
  id: id,
  authorId: 'test-user',
  authorName: 'Test user',
  imageUrl: 'missing-local-story-file',
  createdAt: DateTime.now(),
  isMine: true,
  isLocalFile: true,
);

class _UserFake implements User {
  @override
  String get uid => 'test-user';

  @override
  String? get photoURL => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _AuthRepositoryFake implements AuthRepository {
  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  User? get currentUser => _UserFake();

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommunityPostsFake implements CommunityPostsRepository {
  _CommunityPostsFake({this.failCreatePost = false});

  final bool failCreatePost;

  @override
  Stream<List<CommunityPost>> watchPosts() => Stream.value(const []);

  @override
  Stream<List<CommunityPost>> watchMyPosts() => Stream.value(const []);

  @override
  Future<CommunityPost> createPost({
    required List<XFile> images,
    required String text,
    String? location,
  }) async {
    if (failCreatePost) {
      throw const CommunityPostsException('Post upload failed');
    }
    return _post();
  }

  @override
  Future<void> deletePost(CommunityPost post) async {}

  @override
  Future<void> toggleLike({
    required String postId,
    required bool liked,
  }) async {}
}

class _CommunityStoriesFake implements CommunityStoriesRepository {
  @override
  Stream<List<CommunityStory>> watchStories() => Stream.value(const []);

  @override
  Future<CommunityStory> createStory(XFile image) async =>
      _story('created-story');

  @override
  Future<void> deleteStory(CommunityStory story) async {}
}
