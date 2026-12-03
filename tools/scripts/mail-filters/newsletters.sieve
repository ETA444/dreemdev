require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Studix – Dev (Pragmatic Engineer, GitHub, DataCamp, Google dev/AI, etc.)
###############################################################################

if anyof (
  header :contains "from" [
    "pragmatic engineer",
    "hello@pragmaticengineer.com",
    "newsletter.pragmaticengineer.com",
    "github education",
    "github campus",
    "github classroom",
    "github",
    "datacamp",
    "google developers",
    "google developer",
    "google ai studio",
    "google ai",
    "google cloud",
    "google for developers",
    "gemini for developers",
    "gcp newsletter"
  ],
  header :contains "subject" [
    "The Pragmatic Engineer",
    "Pragmatic Engineer",
    "GitHub Education",
    "GitHub Campus",
    "GitHub Classroom",
    "DataCamp",
    "Google AI Studio",
    "Google AI",
    "Google Cloud",
    "Google for Developers",
    "Gemini for developers",
    "GCP newsletter"
  ]
)
{
  fileinto "Studix/Dev";
  stop;
}

###############################################################################
# Studix – Finance (CoinGecko, Binance, FT, crypto analytics, etc.)
###############################################################################

elsif anyof (
  header :contains "from" [
    "coingecko",
    "geckoterminal",
    "fomoapp",
    "binance",
    "binance academy",
    "financial times",
    "ft.com",
    "ft newsletters",
    "marinade finance",
    "be[in]crypto",
    "beincrypto",
    "santiment",
    "santiment analytics",
    "symbiosis finance",
    "save finance",
	  "sentora research",
    "polymarket",
    "coinmarketcap",
    "defi",
    "onchain data",
	  "Trump Media & Technology Group",
    "quiver quantitative",
    "quiverquant",
    "tradingview",
    "astute investors",
    "astuteinvestors",
    "sentora"
  ],
  header :contains "subject" [
    "CoinGecko",
    "Binance Academy",
    "Binance Learn",
    "Financial Times",
    "FT newsletter",
    "FT Alphaville",
    "Marinade Finance",
    "BeInCrypto",
    "Santiment",
    "Symbiosis Finance",
    "Save Finance",
    "Polymarket",
    "crypto markets",
    "on-chain data",
    "onchain data",
    "DeFi update",
    "bitcoin",
    "ethereum"
  ]
)
{
  fileinto "Studix/Finance";
  stop;
}

###############################################################################
# Studix – Science (Medscape, Aeon, Quanta, Nature Briefing, Science X, etc.)
###############################################################################

elsif anyof (
  header :contains "from" [
    "medscape",
    "aeon",
    "aeon newsletter",
    "quanta magazine",
    "quanta.org",
    "nature briefing",
    "nature.com",
    "science x",
    "sciencex",
    "physorg",
    "medical news",
    "science daily",
	  "universetoday"
  ],
  header :contains "subject" [
    "Medscape",
    "Aeon Weekly",
    "Aeon newsletter",
    "Quanta Magazine",
    "Quanta",
    "Nature Briefing",
    "Nature newsletter",
    "Science X",
    "Phys.org",
    "Science news",
    "research highlights"
  ]
)
{
  fileinto "Studix/Science";
  stop;
}

###############################################################################
# Studix – other newsletters (Andrew Tate / Cobra Tate Substack)
# Keep this ABOVE Spirituality. Match From only, never the Subject, so eBay
# messages about Tate merch stay out of this folder. Do not match all of
# substack.com (The Pragmatic Engineer and other Dev lists use it).
###############################################################################

elsif anyof (
  header :contains "from" [
    "andrew tate",
    "cobra tate",
    "cobracommand@substack.com"
  ],
  address :domain :is "from" [
    "cobratate.com"
  ]
)
{
  fileinto "Studix";
  stop;
}

###############################################################################
# Studix – Spirituality (Jewish learning only: Chabad, Sefaria, MJL, etc.)
# Blocked senders (Kabbalah Centre, Monica Berg, Planetaro, YouVersion, …)
# are filed to Trash by blocked-senders.sieve, which must run first.
###############################################################################

elsif anyof (
  header :contains "from" [
    "chabad",
    "sefaria",
    "mysefer",
    "my jewish learning",
    "myjewishlearning",
    "jewish book council",
    "jewishbooks.org",
    "hidabroot",
    "htv.co.il",
    "jew in the city",
    "jewinthecity",
    "breslov",
    "hebleo",
    "lehmanns",
    "artists for israel",
    "afii.org"
  ],
  header :contains "subject" [
    "Chabad.org",
    "Sefaria",
    "My Jewish Learning",
    "Hayom Yom",
    "Today in Judaism",
    "Daily Tanya",
    "Daily Mitzvah",
    "Parashah",
    "Parshat",
    "Shabbos Sheet",
    "ArtScroll Shabbos Table"
  ],
  address :domain :is "from" [
    "chabad.org",
    "sefaria.org",
    "mysefer.com",
    "myjewishlearning.com",
    "mail.myjewishlearning.com",
    "registration.myjewishlearning.com",
    "jewishbooks.org",
    "htv.co.il",
    "jewinthecity.com",
    "breslov.org",
    "breslov.co.il",
    "hebleo.com",
    "lehmanns.co.uk",
    "afii.org"
  ]
)
{
  fileinto "Studix/Spirituality";
  stop;
}

###############################################################################
# Studix – Politics (The Conversation, ADL, Board of Deputies, ESN, forums, etc.)
###############################################################################

elsif anyof (
  header :contains "from" [
    "the conversation",
    "adl ",
    "anti-defamation",
    "jonathan greenblatt",
    "board of deputies",
    "esn groningen",
    "talencentrum",
    "rijksuniversiteit",
    "openai developer forum",
    "rnc hq",
    "trump organization"
  ],
  header :contains "subject" [
    "The Conversation",
    "ADL Antisemitism Briefing",
    "Community Briefing",
    "ESN Groningen"
  ],
  address :domain :is "from" [
    "theconversation.com",
    "mail.theconversation.com",
    "theconversation.edu.au",
    "adlmail.org",
    "bod.org.uk",
    "esn-groningen.nl",
    "openai1.discoursemail.com",
    "rug.nl",
    "campaigns.rnchq.com",
    "newsletter.trump.com"
  ]
)
{
  fileinto "Studix/Politics";
  stop;
}
