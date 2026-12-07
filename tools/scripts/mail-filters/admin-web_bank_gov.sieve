require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Admin – Web services (pCloud, Google, Proton, Cloudflare, Namecheap, Shopify)
###############################################################################

if allof (
  anyof (
    header :contains "from" [
      "pcloud",
      "google",
      "gmail",
      "proton",
      "proton mail",
      "cloudflare",
      "namecheap",
      "shopify",
      "1password",
      "perplexity",
      "hugging face",
      "huggingface",
      "cursor",
      "anthropic",
      "openai",
      "discord",
      "dropbox",
      "patreon",
      "pinterest",
      "waze",
      "reddit",
      "office_spark",
      "slack",
      "gitlab",
      "gitguardian",
      "dmarcreports"
    ],
    header :contains "subject" [
      "pcloud",
      "google",
      "gmail",
      "proton",
      "proton mail",
      "cloudflare",
      "namecheap",
      "shopify",
      "terms of service",
      "privacy policy",
      "updates to our terms",
      "policy update",
      "legal agreements",
      "общите условия",
      "политиката за защита",
      "правни документи",
      "security notice",
      "security incident",
      "1password",
      "perplexity",
      "huggingface"
    ]
  )
)
{
  fileinto "Admin/Web";
  stop;
}

###############################################################################
# Admin – Dutch government (MijnOverheid, Berichtenbox, DigiD, DUO, Belastingdienst)
###############################################################################

elsif allof (
  anyof (
    header :contains "from" [
      "belastingdienst",
      "mijn overheid",
      "mijnoverheid",
      "berichtenbox",
      "overheid.nl",
      "digid",
      "duo",
      "mijn duo"
    ],
    header :contains "subject" [
      "Belastingdienst",
      "MijnOverheid",
      "Berichtenbox",
      "DigiD",
      "Mijn DUO"
    ],
    address :domain :is "from" [
      "belastingdienst.nl",
      "overheid.nl",
      "mijn.overheid.nl",
      "duo.nl",
      "digid.nl"
    ]
  ),
  true
)
{
  fileinto "Admin/Gov";
  stop;
}

###############################################################################
# Admin – Banking (ABN AMRO, Revolut, UniCredit Bulbank)
###############################################################################

elsif allof (
  anyof (
    header :contains "from" [
      "abn amro",
      "abn-amro",
      "revolut",
      "unicredit bulbank",
      "unicreditbulbank",
	    "venmo",
	    "robinhood",
      "paypal",
      "avici money"
    ],
    header :contains "subject" [
      "ABN AMRO",
      "Revolut",
      "UniCredit Bulbank",
	    "Venmo Quarterly Statement"
    ],
    address :domain :is "from" [
      "nl.abnamro.com",
      "abnamro.com",
      "revolut.com",
      "unicreditgroup.bg",
      "unicreditbulbank.bg",
	    "venmo.com",
	    "robinhood.com",
      "paypal.com",
      "communications.paypal.com",
      "wise.com",
      "avici.money",
      "mails.avici.money",
      "avicimoney.zendesk.com"
    ]
  )
)
{
  fileinto "Admin/Bank";
  stop;
}
