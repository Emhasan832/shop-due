import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/firebase_error_handler.dart';
import '../../../core/errors/result.dart';
import '../../../core/logger/app_logger.dart';

final class FirestoreRemoteSource {
  FirestoreRemoteSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<T> _collection<T extends Object?>(
    String path,
    FromFirestore<T>? fromFirestore,
    ToFirestore<T>? toFirestore,
  ) =>
      _firestore.collection(path).withConverter(
            fromFirestore: fromFirestore ?? _identityFromFirestore,
            toFirestore: toFirestore ?? _identityToFirestore,
          );

  static T _identityFromFirestore<T extends Object?>(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) =>
      snapshot.data() as T;

  static Map<String, dynamic> _identityToFirestore<T extends Object?>(
    T value,
    SetOptions? options,
  ) {
    if (value is Map<String, dynamic>) return value;
    throw ArgumentError.value(value, 'value', 'Must be a Map<String, dynamic>');
  }

  Future<Result<T?>> get<T extends Object?>({
    required String collection,
    required String id,
    Source source = Source.serverAndCache,
    FromFirestore<T>? fromFirestore,
  }) async {
    try {
      final doc = await _collection<T>(
        collection,
        fromFirestore,
        null,
      ).doc(id).get(GetOptions(source: source));
      return Success(doc.data());
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<List<T>>> query<T extends Object?>({
    required String collection,
    QueryBuilder? builder,
    Source source = Source.serverAndCache,
    FromFirestore<T>? fromFirestore,
  }) async {
    try {
      Query<T> query = _collection<T>(
        collection,
        fromFirestore,
        null,
      );
      if (builder != null) {
        query = builder(query) as Query<T>;
      }
      final snapshot = await query.get(GetOptions(source: source));
      final items = snapshot.docs.map((doc) => doc.data()).toList();
      return Success(items);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<List<T>>> queryPaginated<T extends Object?>({
    required String collection,
    required int limit,
    DocumentSnapshot? startAfter,
    QueryBuilder? builder,
    Source source = Source.serverAndCache,
    FromFirestore<T>? fromFirestore,
    ToFirestore<T>? toFirestore,
  }) async {
    try {
      Query<T> query = _collection<T>(
        collection,
        fromFirestore,
        toFirestore,
      );
      if (builder != null) {
        query = builder(query) as Query<T>;
      }
      query = query.limit(limit);
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }
      final snapshot = await query.get(GetOptions(source: source));
      final items = snapshot.docs.map((doc) => doc.data()).toList();
      return Success(items);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<String>> create<T extends Object?>({
    required String collection,
    required T data,
    ToFirestore<T>? toFirestore,
  }) async {
    try {
      final docRef = await _collection<T>(
        collection,
        null,
        toFirestore,
      ).add(data);
      return Success(docRef.id);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<void>> set<T extends Object?>({
    required String collection,
    required String id,
    required T data,
    SetOptions? setOptions,
    ToFirestore<T>? toFirestore,
  }) async {
    try {
      await _collection<T>(
        collection,
        null,
        toFirestore,
      ).doc(id).set(data, setOptions);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<void>> update<T extends Object?>({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(id).update(data);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<void>> delete({
    required String collection,
    required String id,
  }) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Stream<Result<T?>> streamDoc<T extends Object?>({
    required String collection,
    required String id,
    FromFirestore<T>? fromFirestore,
  }) {
    return _collection<T>(
      collection,
      fromFirestore,
      null,
    )
        .doc(id)
        .snapshots()
        .map((snapshot) {
          try {
            return Success<T?>(snapshot.data());
          } catch (e) {
            return Error<T?>(FirebaseErrorHandler.handleFirestoreError(e));
          }
        })
        .handleError((e, st) => AppLogger.error('Firestore stream error', e, st));
  }

  Stream<Result<List<T>>> streamCollection<T extends Object?>({
    required String collection,
    QueryBuilder? builder,
    FromFirestore<T>? fromFirestore,
  }) {
    Query<T> query = _collection<T>(
      collection,
      fromFirestore,
      null,
    );
    if (builder != null) {
      query = builder(query) as Query<T>;
    }
    return query
        .snapshots()
        .map((snapshot) {
          try {
            final items = snapshot.docs.map((doc) => doc.data()).toList();
            return Success(items);
          } catch (e) {
            return Error<List<T>>(
              FirebaseErrorHandler.handleFirestoreError(e),
            );
          }
        })
        .handleError(
          (e, st) => AppLogger.error('Firestore collection stream error', e, st),
        );
  }

  Future<Result<void>> runTransaction(
    Future<void> Function(Transaction transaction) handler,
  ) async {
    try {
      await _firestore.runTransaction(
        (transaction) async => handler(transaction),
      );
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }

  Future<Result<void>> runBatch(
    void Function(WriteBatch batch) handler,
  ) async {
    try {
      final batch = _firestore.batch();
      handler(batch);
      await batch.commit();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleFirestoreError(e));
    }
  }
}

typedef QueryBuilder = Query<Object?> Function(Query<Object?> query);
