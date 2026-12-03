require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Blocked senders (auto-delete)
# Keep this filter FIRST in the Proton filter order so these senders are never
# filed into Studix/Spirituality or Shopping. fileinto "Trash" is Proton's
# normal Delete (recoverable until Trash is emptied). discard is not used,
# so a mistaken match can still be restored.
# YouVersion / Biblica are the Christian Bible app, not Jewish learning.
# Do not match the substring "biblica" (it would also match "biblical").
###############################################################################

if anyof (

  /* 1) Blocked sender domains (exact From domain only) */
  address :domain :is "from" [
    "kabbalahcentre.com",
    "rethinklife.today",
    "theionpublishing.com",
    "troybooks.co.uk",
    "ascendingflame.com",
    "ascendingflame.org",
    "planetaro.com",
    "mindvalley.com",
    "mailer.mindvalley.com",
    "hello.mindvalley.com",
    "daemonic-dreams.co.uk",
    "daemonicdreams.com",
    "youversion.com",
    "bible.com",
    "mail.bible.com",
    "biblica.com",
    "mail.biblica.com"
  ],

  /* 2) Display names and addresses on shared hosts (Substack, Wix, Mailchimp,
        Gmail, eBay, Stripe, Apple TestFlight). Do not match the host itself. */
  header :contains "from" [
    "asenath mason",
    "sorita d'este",
    "sorita deste",
    "avalonia",
    "avaloniabooks",
    "theion publishing",
    "troy books",
    "temple of ascending flame",
    "ascending flame",
    "kabbalah centre",
    "monica berg",
    "daemonic dreams",
    "dæmonic dreams",
    "daemonicdreamsstore",
    "mindvalley",
    "planetaro",
    "courtyard books",
    "youversion"
  ],

  /* 3) Planetaro TestFlight / app-update mail that comes from Apple */
  header :contains "subject" [
    "Planetaro"
  ],

  /* 4) New-age / astrology TestFlight invites */
  header :contains "subject" [
    "Astrology Widgets",
    "Lunar & Sky"
  ]
)
{
  fileinto "Trash";
  stop;
}

###############################################################################
# eBay member-message notifications (duplicate of the in-app inbox)
# Must stay in this first-position filter. Both tests are required:
# members.ebay.* (uk, de, com, in, …) AND subject "sent a message about".
# Official eBay order, payment, shipping, incomplete-order and security
# mail comes from ebay@ebay.com (and similar), not members.ebay.*, and
# does not use that subject, so it stays in Inbox. Do not match
# X-Ebay-Mailtracker alone — official mail uses that header too.
###############################################################################

if allof (
  address :domain :matches "from" [
    "members.ebay.*",
    "*.members.ebay.*"
  ],
  header :contains "subject" [
    "sent a message about"
  ]
)
{
  fileinto "Trash";
  stop;
}
