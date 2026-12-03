require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Career – DXB job search (ATS, job boards, recruiter + application replies)
# Files into Creatrix/Career/DXB. Keep this filter ABOVE Admin/2FA, Shopping and
# Promotions in the Proton filter order so job mail is never swallowed by them.
###############################################################################

# Helper: one-time codes stay with Admin/2FA
if header :contains "subject" [
    "verification code",
    "security code",
    "login code",
    "sign-in code",
    "one-time password",
    "one-time passcode",
    "password reset",
    "reset your password"
  ]
{
    return;
}

if anyof (

  /* 1) ATS platforms and assessment tools (From domain, subdomains included) */
  address :domain :matches "from" [
    "greenhouse.io",
    "*.greenhouse.io",
    "greenhouse-mail.io",
    "*.greenhouse-mail.io",
    "lever.co",
    "*.lever.co",
    "ashbyhq.com",
    "*.ashbyhq.com",
    "workable.com",
    "*.workable.com",
    "workablemail.com",
    "*.workablemail.com",
    "myworkday.com",
    "*.myworkday.com",
    "myworkdayjobs.com",
    "*.myworkdayjobs.com",
    "smartrecruiters.com",
    "*.smartrecruiters.com",
    "icims.com",
    "*.icims.com",
    "jobvite.com",
    "*.jobvite.com",
    "recruitee.com",
    "*.recruitee.com",
    "teamtailor.com",
    "*.teamtailor.com",
    "bamboohr.com",
    "*.bamboohr.com",
    "breezy.hr",
    "*.breezy.hr",
    "personio.de",
    "*.personio.de",
    "personio.com",
    "*.personio.com",
    "join.com",
    "*.join.com",
    "pinpointhq.com",
    "*.pinpointhq.com",
    "taleo.net",
    "*.taleo.net",
    "successfactors.com",
    "*.successfactors.com",
    "successfactors.eu",
    "*.successfactors.eu",
    "hirevue.com",
    "*.hirevue.com",
    "hackerrank.com",
    "*.hackerrank.com",
    "codesignal.com",
    "*.codesignal.com",
    "codility.com",
    "*.codility.com",
    "testgorilla.com",
    "*.testgorilla.com"
  ],

  /* 2) Job boards (Gulf first, then remote / startup boards) */
  address :domain :matches "from" [
    "bayt.com",
    "*.bayt.com",
    "gulftalent.com",
    "*.gulftalent.com",
    "naukrigulf.com",
    "*.naukrigulf.com",
    "indeed.com",
    "*.indeed.com",
    "indeedemail.com",
    "*.indeedemail.com",
    "wellfound.com",
    "*.wellfound.com",
    "welcometothejungle.com",
    "*.welcometothejungle.com",
    "otta.com",
    "*.otta.com",
    "remoteok.com",
    "*.remoteok.com",
    "weworkremotely.com",
    "*.weworkremotely.com",
    "scrolltalents.online",
    "*.scrolltalents.online"
  ],

  /* 3) LinkedIn job alerts, messages and applications only (not invitations or feed) */
  allof (
    address :domain :matches "from" [
      "linkedin.com",
      "*.linkedin.com"
    ],
    address :localpart :is "from" [
      "jobalerts-noreply",
      "jobs-noreply",
      "jobs-listings",
      "messages-noreply",
      "inmail-hit-reply",
      "hiring-noreply"
    ]
  ),

  /* 4) Application / interview status wording in the Subject (any sender) */
  header :contains "subject" [
    "thank you for applying",
    "thanks for applying",
    "thank you for your application",
    "thanks for your application",
    "your application to",
    "your application for",
    "your application at",
    "your application with",
    "your application was",
    "your application has",
    "your application status",
    "application received",
    "application update",
    "application status",
    "received your application",
    "regarding your application",
    "update on your application",
    "your candidacy",
    "interview invitation",
    "invitation to interview",
    "schedule an interview",
    "schedule your interview",
    "interview scheduled",
    "interview confirmation",
    "phone screen",
    "technical interview",
    "coding challenge",
    "take-home",
    "online assessment",
    "move forward with your application",
    "not moving forward",
    "job offer",
    "offer letter",
    "role at",
    "engineering opening",
    "job opening",
    "we're hiring",
    "open role",
    "open position"
  ],

  /* 5) Recruiter / talent-team mailboxes (From local part) */
  address :localpart :is "from" [
    "careers",
    "recruiting",
    "recruitment",
    "recruiter",
    "talent",
    "talentacquisition",
    "applications",
    "hiring"
  ]
)
{
  fileinto "Creatrix/Career/DXB";
  stop;
}
