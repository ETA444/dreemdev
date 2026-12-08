require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Studix – Grok (xAI / Grok mail, incl. daily digests)
# Place it after Trading and before Newsletters in the Proton filter order.
# 2FA, Web/Bank/Gov and Invoices run first, so login codes and receipts from
# xAI are still filed there. Studix/Grok must already exist in Proton.
###############################################################################

if anyof (
  address :domain :matches "from" [
    "x.ai",
    "*.x.ai",
    "grok.com",
    "*.grok.com"
  ],
  header :contains "from" [
    "grok"
  ],
  header :contains "subject" [
    "grok",
    "snark tzu"
  ]
)
{
  fileinto "Studix/Grok";
  stop;
}
