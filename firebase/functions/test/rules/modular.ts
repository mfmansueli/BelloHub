import type { RulesTestContext } from '@firebase/rules-unit-testing';
import type { Firestore } from 'firebase/firestore';
import type { FirebaseStorage } from 'firebase/storage';

// @firebase/rules-unit-testing hands out the compat SDK objects, and its documentation passes them to the modular
// functions (`doc`, `ref`, ...), which accept them at run time. The type-aware lint
// (no-unsafe-class-instance-assignment) rightly refuses a compat Firestore where the modular class is expected, so the
// one conversion lives here, named, instead of at every call. Storage needs no cast: its declared type is enough.

export const firestoreOf = (context: RulesTestContext): Firestore => context.firestore() as unknown as Firestore;

export const storageOf = (context: RulesTestContext): FirebaseStorage => context.storage();
