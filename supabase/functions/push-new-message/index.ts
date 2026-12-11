// Sends a push (FCM HTTP v1) to the other person of a consultation when a
// new chat message is saved. Called by a Supabase Database Webhook on
// INSERT into public.messages.
//
// The Firebase service account JSON is NOT in this file: it is stored in
// Supabase > Edge Functions > Secrets as FIREBASE_SERVICE_ACCOUNT.
// Only the message preview is sent, never medicine or health data.

import { createClient } from "npm:@supabase/supabase-js@2";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
  token_uri: string;
};

const account: ServiceAccount = JSON.parse(
  Deno.env.get("FIREBASE_SERVICE_ACCOUNT") ?? "{}",
);

// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are given to every Edge
// Function by Supabase. The service role stays on the server.
const db = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

Deno.serve(async (req) => {
  try {
    const payload = await req.json();
    if (payload.type !== "INSERT" || !payload.record?.id) {
      return new Response("ignored", { status: 200 });
    }
    // Read the message again from the database instead of trusting the
    // request body, so only real chat messages can trigger a push.
    const { data: message } = await db
      .from("messages")
      .select("consultation_id, sender_role, text")
      .eq("id", payload.record.id)
      .single();
    if (!message) return new Response("no message", { status: 200 });

    // Who should get the push: the doctor if the patient wrote, and the
    // patient if the doctor wrote.
    const { data: consultation } = await db
      .from("consultations")
      .select("patient_id, patient_name, doctors(user_id, name)")
      .eq("id", message.consultation_id)
      .single();
    if (!consultation) return new Response("no consultation", { status: 200 });

    const doctor = consultation.doctors as unknown as {
      user_id: string | null;
      name: string;
    };
    const fromPatient = message.sender_role === "patient";
    const receiver = fromPatient ? doctor.user_id : consultation.patient_id;
    const title = fromPatient ? consultation.patient_name : doctor.name;
    if (!receiver) return new Response("no receiver", { status: 200 });

    const { data: tokens } = await db
      .from("device_tokens")
      .select("token")
      .eq("user_id", receiver);
    if (!tokens || tokens.length === 0) {
      return new Response("no device", { status: 200 });
    }

    const accessToken = await googleAccessToken();
    const body = String(message.text).slice(0, 120);
    let sent = 0;
    for (const { token } of tokens) {
      const res = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body },
              data: { consultation_id: message.consultation_id },
              android: { priority: "high" },
            },
          }),
        },
      );
      if (res.ok) {
        sent++;
      } else if (res.status === 404) {
        // The app was uninstalled: forget this token.
        await db.from("device_tokens").delete().eq("token", token);
      } else {
        console.error("FCM error", res.status, await res.text());
      }
    }
    return new Response(JSON.stringify({ sent }), { status: 200 });
  } catch (e) {
    console.error(e);
    return new Response("error", { status: 500 });
  }
});

// Google OAuth: sign a short JWT with the service account key, then trade
// it for an access token that is allowed to send FCM messages.
async function googleAccessToken(): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: "RS256", typ: "JWT" };
  const claims = {
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: account.token_uri,
    iat: now,
    exp: now + 3600,
  };
  const unsigned = `${base64url(JSON.stringify(header))}.${
    base64url(JSON.stringify(claims))
  }`;

  const pem = account.private_key
    .replace(/-----[^-]+-----/g, "")
    .replace(/\s/g, "");
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsigned),
  );

  const res = await fetch(account.token_uri, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${base64url(new Uint8Array(signature))}`,
    }),
  });
  const json = await res.json();
  if (!json.access_token) throw new Error(`Google OAuth failed: ${JSON.stringify(json)}`);
  return json.access_token;
}

function base64url(input: string | Uint8Array): string {
  const bytes = typeof input === "string"
    ? new TextEncoder().encode(input)
    : input;
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
