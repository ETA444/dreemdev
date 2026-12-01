require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Shopping / Promotions catch-all (bulk mail no specific filter claimed)
# Keep this filter LAST in the Proton filter order. Anything that carries a
# List-Unsubscribe / List-Id header or "Precedence: bulk" and was not filed by
# an earlier filter lands in Shopping/Promotions/General.
###############################################################################

# Helper: skip transactional / important emails and senders worth keeping in Inbox
if anyof (
  header :contains "subject" [
    "order confirmation",
    "your order has",
    "your order is",
    "invoice",
    "receipt",
    "payment confirmation",
    "billing statement",
    "subscription updated",
    "subscription renewed",
    "verification code",
    "security code",
    "login code",
    "password reset",
    "security alert"
  ],

  /* Own domains and accounts I actively use */
  address :domain :matches "from" [
    "dreemcorp.com",
    "georgedreemer.com",
    "pm.me",
    "protonmail.ch",
    "cursor.com",
    "*.cursor.com",
    "x.ai",
    "*.x.ai",
    "x.com",
    "picsart.com",
    "*.picsart.com"
  ]
)
{
    # Do nothing: leave these in Inbox
    return;
}

if anyof (
  exists "list-unsubscribe",
  exists "list-id",
  header :contains "precedence" ["bulk", "list", "junk"]
)
{
  fileinto "Shopping/Promotions/General";
  stop;
}
