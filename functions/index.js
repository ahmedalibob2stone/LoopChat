const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

async function deleteOldStatuses() {
  const now = new Date();
  const cutoff = new Date(now.getTime() - 24 * 60 * 60 * 1000);

  const snapshot = await db.collection("status")
      .where("createdAt", "<", cutoff)
      .get();

  const batch = db.batch();
  snapshot.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();

  console.log(`Deleted ${snapshot.size} old statuses`);
}


exports.deleteOldStatusesOnce = functions.https.onRequest(async (req, res) => {
  try {
    await deleteOldStatuses();
    res.send("Deleted old statuses successfully!");
  } catch (error) {
    console.error(error);
    res.status(500).send("Error deleting old statuses");
  }
});

exports.deleteOldStatusesScheduled = functions.pubsub
    .schedule("every 1 hours")
    .onRun(async (context) => {
      await deleteOldStatuses();
    });
