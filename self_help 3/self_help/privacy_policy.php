<?php

// Function to display the privacy policy content
function display_privacy_policy() {
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Privacy Policy – Self Help Group</title>
  <meta name="description" content="Privacy Policy for Self Help Group app." />
  <style>
    :root{
      --bg:#f6f7fb; --card:#ffffff; --text:#1f2937; --muted:#4b5563; --accent:#2563eb; --border:#e5e7eb;
    }
    *{box-sizing:border-box}
    body{
      margin:0; font-family:system-ui,-apple-system,Segoe UI,Roboto,Ubuntu,'Helvetica Neue',Arial;
      line-height:1.65; color:var(--text); background:var(--bg);
    }
    .wrap{
      max-width:900px; margin:48px auto; padding:0 16px;
    }
    .card{
      background:var(--card); border:1px solid var(--border); border-radius:16px;
      box-shadow:0 8px 24px rgba(0,0,0,0.06); padding:28px;
    }
    h1{font-size:2rem; margin:0 0 8px}
    h2{font-size:1.25rem; margin:28px 0 10px}
    h3{font-size:1.05rem; margin:20px 0 8px}
    p,li{color:var(--muted)}
    .muted{color:var(--muted)}
    .badge{
      display:inline-block; background:rgba(37,99,235,.08); color:var(--accent);
      padding:4px 10px; border-radius:999px; font-size:.85rem; margin-top:6px;
    }
    ul{padding-left:20px}
    a{color:var(--accent); text-decoration:none}
    a:hover{text-decoration:underline}
    footer{
      margin-top:24px; font-size:.9rem; color:var(--muted); text-align:center;
    }
  </style>
</head>
<body>
  <div class="wrap">
    <div class="card">
      <header>
        <h1>Privacy Policy</h1>
        <div class="badge">Effective Date: September 5, 2025</div>
        <p class="muted">This Privacy Policy explains how Self Help Group (“we”, “our”, “us”) collects, uses, and protects information when you use our Self Help Group application.</p>
      </header>

      <h2>1) Information We Collect</h2>
      <h3>Personal Information</h3>
      <p>Name, gender, date of birth, phone number, email, Aadhaar number, PAN number, and address.</p>

      <h3>Group &amp; Loan Information</h3>
      <p>Member profiles, loan applications, approvals, repayments, balances, and related financial records.</p>

      <h3>Usage Data</h3>
      <p>Device details, IP address, operating system, browser type, access times, and pages viewed in the app.</p>

      <h2>2) How We Use Your Information</h2>
      <ul>
        <li>Manage group membership and member records.</li>
        <li>Process and track loan applications and repayments.</li>
        <li>Calculate interest, EMIs, and repayment schedules.</li>
        <li>Improve app performance, security, and user experience.</li>
        <li>Support transparency and reporting within the self-help group.</li>
      </ul>

      <h2>3) Sharing of Information</h2>
      <p>We do not sell your data. We may share information:</p>
      <ul>
        <li>With group leaders/administrators for group management.</li>
        <li>With service providers who support app operations (under confidentiality obligations).</li>
        <li>When required by law, regulation, or legal process.</li>
        <li>With your explicit consent for a specified purpose.</li>
      </ul>

      <h2>4) Data Retention</h2>
      <p>We retain personal and loan data while you are an active member and as required by applicable law. Thereafter, data may be archived or securely deleted.</p>

      <h2>5) Data Security</h2>
      <p>We use reasonable safeguards (encryption, secure storage, access controls). No method of transmission or storage is 100% secure.</p>

      <h2>6) Children’s Privacy</h2>
      <p>Our services are not directed to individuals under 13. We do not knowingly collect data from children.</p>

      <h2>7) Your Rights</h2>
      <p>Subject to law, you may request access, correction, or deletion of your personal data by contacting us.</p>

      <h2>8) Changes to This Policy</h2>
      <p>We may update this Policy. Changes will be posted here. Continued use of the app means you accept the updated Policy.</p>

      <h2>9) Contact Us</h2>
      <p> Email: <a href="app.simats@saveetha.com">app.simats@saveetha.com</a></p>

      <footer>
        © 2025 Simats. All rights reserved.
      </footer>
    </div>
  </div>
</body>
</html>
<?php
}

// Call the function
display_privacy_policy();
?>
