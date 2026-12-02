import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triply/features/common/auth/data/auth_repository.dart';
import 'package:triply/features/tourist/community/data/community_posts_repository.dart';
import 'package:triply/features/tourist/community/model/community_post.dart';
import 'package:triply/features/tourist/user_profile/cubit/profile_details_cubit.dart';
import 'package:triply/features/tourist/user_profile/cubit/profile_details_state.dart';
import 'package:triply/features/tourist/user_profile/cubit/profile_posts_cubit.dart';
import 'package:triply/features/tourist/user_profile/cubit/profile_posts_state.dart';

void main() {
  test(
    'profile details discard the previous account and ignore stale reads',
    () async {
      final repository = _ProfileRepository();
      final cubit = ProfileDetailsCubit(
        userId: 'account-a',
        authRepository: repository,
      );
      addTearDown(cubit.close);

      await Future<void>.delayed(Duration.zero);
      expect(repository.reads, ['account-a']);

      cubit.setAccount('account-b');
      expect(cubit.state, isA<ProfileDetailsLoading>());
      expect(cubit.state.name, isEmpty);

      repository.completions['account-a']!.complete({
        'displayName': 'Previous account',
      });
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<ProfileDetailsLoading>());
      expect(cubit.state.name, isEmpty);

      repository.completions['account-b']!.complete({
        'displayName': 'Current account',
      });
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<ProfileDetailsReady>());
      expect(cubit.state.name, 'Current account');

      cubit.setAccount(null);
      expect(cubit.state.name, isEmpty);
      expect(cubit.state.hasLoaded, isTrue);
    },
  );

  test('profile posts rebind to the new account and clear on logout', () async {
    final repository = _CommunityPostsRepository();
    final cubit = ProfilePostsCubit(postsRepository: repository);
    addTearDown(cubit.close);
    addTearDown(repository.close);

    cubit.setAccount('account-a');
    final previousAccountPost = _post(id: 'a', authorId: 'account-a');
    repository.streams[1].add([previousAccountPost]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.myPosts('account-a'), [previousAccountPost]);

    cubit.setAccount('account-b');
    expect(cubit.posts, isEmpty);
    expect(cubit.state, isA<ProfilePostsLoading>());

    final currentAccountPost = _post(id: 'b', authorId: 'account-b');
    repository.streams[2].add([currentAccountPost]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.myPosts('account-b'), [currentAccountPost]);
    expect(cubit.myPosts('account-a'), isEmpty);

    cubit.setAccount(null);
    expect(cubit.posts, isEmpty);
    expect(cubit.state, isA<ProfilePostsSuccess>());
  });
}

CommunityPost _post({required String id, required String authorId}) =>
    CommunityPost(
      id: id,
      authorId: authorId,
      authorName: 'Traveler',
      authorAvatarUrl: '',
      location: '',
      text: '',
      likesCount: 0,
      commentsCount: 0,
    );

class _ProfileRepository implements AuthRepository {
  final reads = <String>[];
  final completions = <String, Completer<Map<String, dynamic>?>>{};

  @override
  Future<Map<String, dynamic>?> getUserProfile(String uid) {
    reads.add(uid);
    return (completions[uid] ??= Completer<Map<String, dynamic>?>()).future;
  }

  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommunityPostsRepository implements CommunityPostsRepository {
  final streams = <StreamController<List<CommunityPost>>>[];

  @override
  Stream<List<CommunityPost>> watchMyPosts() {
    final controller = StreamController<List<CommunityPost>>();
    streams.add(controller);
    return controller.stream;
  }

  Future<void> close() async {
    for (final stream in streams) {
      await stream.close();
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
