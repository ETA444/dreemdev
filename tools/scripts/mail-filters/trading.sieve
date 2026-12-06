require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Creatrix – Trading / Crypto (exchanges, wallets, on-ramps, NFT marketplaces)
###############################################################################

if anyof (
  header :contains "from" [
    "gate.io",
    "gate.com",
    "gmgn",
    "marinade",
    "moonpay",
    "opensea",
    "bleap",
    "topper",
    "crypto.com",
	  "fomoapp_at_mail_beehiiv_com_z2p4c7wtmy_0cd1963d@privaterelay.appleid.com"
  ],
  address :domain :is "from" [
    "sendpromo.gate.io",
    "mail.moonpay.com",
    "mail.opensea.io",
    "info.opensea.io",
    "gmgn.ai",
    "marinade.finance",
    "bleap.finance",
    "mail.topperpay.com",
    "marketing.topperpay.com",
    "crypto.com",
    "mail.crypto.com"
  ]
)
{
  fileinto "Creatrix/Trading/Crypto";
  stop;
}

###############################################################################
# Creatrix – Trading / Stocks (broker notices, proxy voting)
###############################################################################

elsif anyof (
  header :contains "from" [
    "etoro",
    "proxyvote"
  ],
  address :domain :is "from" [
    "voting.etoro.com",
    "proxyvote.com"
  ]
)
{
  fileinto "Creatrix/Trading/Stocks";
  stop;
}

###############################################################################
# Creatrix – Trading / Real Estate (Stake)
###############################################################################

elsif anyof (
  header :contains "from" [
    "stake team",
    "what's at stake",
    "from stake"
  ],
  address :domain :is "from" [
    "getstake.com"
  ]
)
{
  fileinto "Creatrix/Trading/Real Estate";
  stop;
}
