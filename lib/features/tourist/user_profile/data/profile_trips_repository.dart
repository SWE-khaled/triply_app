import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class ProfileTripsRepository {
  Stream<int> watchTripsCount(String userId);
}

class FirestoreProfileTripsRepository implements ProfileTripsRepository {
  FirestoreProfileTripsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String bookingsCollection = 'bookings';
  static const Set<String> countedStatuses = {'pending', 'confirmed'};

  final FirebaseFirestore _firestore;

  @override
  Stream<int> watchTripsCount(String userId) => _firestore
      .collection(bookingsCollection)
      .where('touristId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) => countBookings(snapshot.docs.map((doc) => doc.data())));

  static int countBookings(Iterable<Map<String, dynamic>> bookings) => bookings
      .where((booking) => countedStatuses.contains(booking['status']))
      .length;
}
