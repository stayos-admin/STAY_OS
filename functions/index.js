const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { setGlobalOptions } = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();

// Optional: limit instances for cost control
setGlobalOptions({ maxInstances: 10 });

exports.sendComplaintNotification = onDocumentCreated(
  "complaints/{complaintId}",
  async (event) => {

    const complaintData = event.data.data();

    if (!complaintData) {
      console.log("No complaint data found");
      return;
    }

    const name = complaintData.name;
    const category = complaintData.category;
    const room = complaintData.room;

    // Get all warden tokens
    const tokensSnapshot = await admin.firestore()
      .collection("warden_tokens")
      .get();

    const tokens = [];

    tokensSnapshot.forEach(doc => {
      const token = doc.data().token;
      if (token) tokens.push(token);
    });

    if (tokens.length === 0) {
      console.log("No warden tokens found");
      return;
    }

    const message = {
      notification: {
        title: "New Complaint 🚨",
        body: `${name} (${room}) submitted a ${category} complaint`,
      },
      tokens: tokens,
    };

    await admin.messaging().sendEachForMulticast(message);

    console.log("Notification sent successfully");
  }
);
