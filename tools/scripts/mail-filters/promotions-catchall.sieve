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
# List-Unsubscribe, List-Unsubscribe-Post, List-Id, or "Precedence: bulk" and was not filed by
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
    "security alert",
    "deine bestellung",
    "versandbestätigung",
    "zugestellt",
    "вашата поръчка",
    "поръчка №",
    "е получена успешно",
    "доставена",
    "изпратена",
    "purchase is confirmed",
    "payment was successful",
    "order received",
    "документ за продажба",
    "е потвърдена",
    "bestätigt",
    "wurde versandt"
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
    "picsart.com"
  ]
)
{
    # Do nothing: leave these in Inbox
    return;
}

# Apple Hide My Email often keeps List-Unsubscribe-Post but drops
# List-Unsubscribe, so the Post header is enough of a bulk signal here.
if anyof (
  exists "list-unsubscribe",
  exists "list-unsubscribe-post",
  exists "list-id",
  header :contains "precedence" ["bulk", "list", "junk"]
)
{
  fileinto "Shopping/Promotions/General";
  stop;
}
