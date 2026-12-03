import type { Firestore } from 'firebase-admin/firestore';

export interface Found {
  path: string;
  text: string;
}

/** Every document in the database, at any depth, as a path and its JSON. */
export async function everything(db: Firestore): Promise<Found[]> {
  const found: Found[] = [];
  const walk = async (collections: FirebaseFirestore.CollectionReference[]): Promise<void> => {
    for (const collection of collections) {
      for (const ref of await collection.listDocuments()) {
        const snapshot = await ref.get();
        if (snapshot.exists) found.push({ path: ref.path, text: JSON.stringify(snapshot.data()) });
        await walk(await ref.listCollections());
      }
    }
  };
  await walk(await db.listCollections());
  return found;
}
