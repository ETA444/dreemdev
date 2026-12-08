require ["include", "environment", "variables", "relational",
         "comparator-i;ascii-numeric", "spamtest", "fileinto"];

# Generated: Do not run this script on spam messages
if allof (environment :matches "vnd.proton.spam-threshold" "*",
          spamtest :value "ge" :comparator "i;ascii-numeric" "${1}")
{
    return;
}

###############################################################################
# Shopping / Promotions filter
###############################################################################

# Helper: skip transactional / important order-related emails
if allof (
  header :contains "subject" [
    "order confirmation",
    "your order has",
    "your order is",
    "your order was",
    "your order #",
    "your order will",
    "your order from",
    "sent a message about",
    "order received",
    "order update",
    "order status",
    "order details",
    "shipping confirmation",
    "your package",
    "has shipped",
    "out for delivery",
    "delivery update",
    "delivery confirmation",
    "invoice",
    "receipt",
    "payment confirmation",
    "billing statement",
    "subscription updated",
    "subscription renewed"
  ],
  true   # explicit allof block even if only one test; easier to extend later
)
{
    # Do nothing: leave these in Inbox
    return;
}

if anyof (

  /* 1) Subject contains classic promo / sale language (non-transactional) */
  /* header :contains "subject" [
    "% off",
    "percent off",
    "off everything",
    "sitewide sale",
    "site-wide sale",
    "sale ends",
    "sale starts",
    "flash sale",
    "clearance",
    "last chance",
    "final hours",
    "final sale",
    "deal",
    "deals",
    "special offer",
    "offer ends",
    "offer expires",
    "limited time",
    "today only",
    "this weekend",
    "discount",
    "extra discount",
    "exclusive discount",
    "promo code",
    "promotion",
    "coupon",
    "voucher",
    "saving",
    "savings",
    "save now",
    "bogo",
    "buy one get one",
    "free shipping",
    "free delivery",
    "free gift"
  ], */

  /* 2) Clothing / streetwear / fashion sender domains (alphabetical, strict) */
  address :domain :is "from" [
    "aimeleondore.com",
    "altowatches.fr",
	"arnodefrance.com",
    "alwaysdowhatyoushoulddo.com",
    "an-appendage.com",
    "antisocialsocialclub.com",
    "arte-antwerp.com",
    "askyurself.com",
    "ayelayen.com",
    "balewink.com",
    "baltic-watches.com",
    "bape.com",
    "brokenheartofficial.com",
	  "brokenplanet.com",
    "chaosgone.global",
    "corteiz.com",
    "crocs-email.com",
    "davril.com",
    "derschutze.com",
    "disarrayclth.com",
    "dividetheyouth.com",
    "dm.casio.info",
    "drovision.com",
    "easysltn.com",
    "edhardy.eu",
    "em.underarmour.com",
    "email.houseoffraser.co.uk",
    "email.sportsdirect.de",
    "enternostalgia.com",
    "eu.ridge.com",
	"eu.youngla.com",
    "eu.supreme.com",
	"ekster.com",
    "fainz.de",
    "falsebranding.com",
    "fans.theorchard.com",
    "fearofgod.com",
    "g.shopifyemail.com",
    "g59records.com",
    "gallerydepartment.com",
    "glogangworldwide.com",
    "gnarcotic.com",
    "hellstar.com",
    "hippolytebrun.com",
    "hostbrand.es",
    "ironiedelamour.com",
    "kankanreallyrich.com",
    "kingspider.co",
    "krypt0wrld.com",
	"laarvee.com",
    "letmebeclear.eu",
    "livevlonedievlone.com",
    "losangelesarchive.com",
    "lostboysarchives.com",
    "mail.otrium.com",
    "mail.studio.co.uk",
    "michabilous.online",
    "mingalondon.com",
    "monsternum.com",
    "moonlightmansion.com",
    "moremoneymorelove.de",
    "moistglobal.com",
    "mschf.com",
    "mstrwatches.nl",
    "news.arcteryx.com",
    "news.ftshp.de",
    "news.plein.com",
    "news.secretsales.com",
    "news.vans.com",
    "newsletter.thenorthface.com",
	"nocta.com",
    "notbasic.de",
	"onvandylab.org",
    "octobersveryown.net",
    "palandra.com.pl",
	"pitviper.com",
    "psychwardusa.com",
    "rareeverywhere.com",
    "ransom.store",
    "representclo.com",
    "revenge.io",
	"reliked.com",
    "rhymiix.com",
    "ridgewallet.eu",
    "ripndipclothing.com",
    "section8official.com",
    "selectshop.eu",
    "sevenheavens.de",
    "shopcurse.com",
    "sidearts.fr",
    "spaceonewatches.com",
    "supreme.com",
    "supremenewyork.com",
    "superrradical.com",
    "syna.store",
	"theharmonic.com.au",
    "trapstarlondon.com",
    "trendtvision.com",
    "umgstores.com",
    "us.umusic-online.com",
    "vicinityclo.de",
    "viperr.world",
    "wasted.fr",
    "yeat.shop",
    "yeezy.com",
    "ye.yeezy.com"
  ],

  /* 3) Brand names (streetwear + big sneaker/fashion) in From or Subject */
  anyof (
    header :contains "from" [
      "aime leon dore",
      "aimeleondore",
	  "arnodefrance",
      "always do what you should do",
      "an-appendage",
      "antisocialsocialclub",
      "arte-antwerp",
      "askyurself",
      "bape",
      "brokenheartofficial",
      "casio",
      "chaosgone",
      "corteiz",
      "crocs",
      "derschutze",
      "disarrayclth",
      "dividetheyouth",
      "drovision",
      "enternostalgia",
      "supreme",
      "fainz",
      "falsebranding",
      "fear of god",
      "shopify",
      "gallery dept",
      "gallery department",
      "glogang",
      "glogangworldwide",
      "gnarcotic",
      "hellstar",
      "hippolytebrun",
      "hostbrand",
      "house of fraser",
      "sportsdirect",
      "ironiedelamour",
      "kankanreallyrich",
      "kingspider",
      "krypt0wrld",
      "letmebeclear",
      "los angeles archive",
	  "vandythepink",
      "vlone",
	  "laarvee",
      "lostboysarchives",
      "michabilous",
      "monsternum",
      "moonlightmansion",
      "moistglobal",
      "more money more love",
      "mschf",
	  "nocta",
      "notbasic",
	  "nubeo watches",
      "octobers very own",
      "otrium",
      "palandra",
	  "palm angels",
	  "pit viper",
      "psychwardusa",
      "rareeverywhere",
      "ransom",
      "representclo",
      "represent",
      "revenge",
	  "reliked",
      "ridge wallet",
      "ridgewallet",
      "secretsales",
      "ftshp",
      "selectshop",
      "shopcurse",
      "sidearts",
      "superrradical",
      "syna",
	  "swarovski",
      "trapstar",
      "trapstarlondon",
      "trendtvision",
      "vicinityclo",
      "viperr",
      "wasted",
      "yeezy",
	  "young la",
	  "YoungLA",

      "nike",
      "adidas",
      "new balance",
      "jordan",
      "asics",
      "converse",
      "vans",
      "reebok",
      "puma",
      "stussy",
      "patta",
      "balenciaga",
      "amiri",
      "balmain",
      "arcteryx",
      "plein"
    ],
    header :contains "subject" [
      "aime leon dore",
      "aimeleondore",
      "always do what you should do",
      "an-appendage",
      "antisocialsocialclub",
      "arte-antwerp",
      "askyurself",
      "bape",
      "brokenheartofficial",
      "chaosgone",
      "corteiz",
      "crocs",
      "derschutze",
      "disarrayclth",
      "dividetheyouth",
      "drovision",
      "enternostalgia",
      "supreme",
      "fainz",
      "falsebranding",
      "fear of god",
      "shopify",
      "gallery dept",
      "gallery department",
      "glogang",
      "glogangworldwide",
      "gnarcotic",
      "hellstar",
      "hippolytebrun",
      "hostbrand",
      "house of fraser",
      "sportsdirect",
      "ironiedelamour",
      "kankanreallyrich",
      "kingspider",
      "krypt0wrld",
      "letmebeclear",
      "los angeles archive",
      "vlone",
      "lostboysarchives",
      "michabilous",
      "monsternum",
      "moonlightmansion",
      "moistglobal",
      "more money more love",
      "mschf",
	  "nocta",
      "notbasic",
      "octobers very own",
      "otrium",
      "palandra",
      "psychwardusa",
      "rareeverywhere",
      "ransom",
      "representclo",
      "represent",
      "revenge",
      "ridge wallet",
      "ridgewallet",
      "secretsales",
      "ftshp",
      "selectshop",
      "shopcurse",
      "sidearts",
      "superrradical",
      "syna",
      "trapstar",
      "trapstarlondon",
      "trendtvision",
      "vicinityclo",
      "viperr",
      "wasted",
      "yeezy",
	  "youngla",
      "nike",
      "adidas",
      "new balance",
      "jordan",
      "asics",
      "converse",
      "vans",
      "reebok",
      "puma",
      "stussy",
      "patta",
      "balenciaga",
      "amiri",
      "balmain",
      "arcteryx",
      "plein"
    ]
  )

) {
  fileinto "Shopping/Promotions/Fashion";
  stop;
}


###############################################################################
# Shopping – Books (bookstores, publishers, book resellers)
###############################################################################

elsif anyof (
  header :contains "from" [
    "blackwell",
    "blackwells",
    "world of books",
    "worldofbooks",
    "lehmanns",
    "webuybooks",
    "we buy books",
    "awesomebooks",
    "awesome books",
    "better world books",
    "betterworldbooks",
    "bookdelivery",
    "book delivery",
    "princeton university press",
    "abebooks",
    "pimsleur"
  ],
  header :contains "subject" [
    "Blackwell",
    "World of Books",
    "Lehmanns",
    "WeBuyBooks",
    "We Buy Books",
    "AwesomeBooks",
    "Awesome Books",
    "BetterWorldBooks",
    "Better World Books",
    "BookDelivery",
    "Book Delivery"
  ]
)
{
  fileinto "Shopping/Promotions/Books";
  stop;
}

###############################################################################
# Shopping – Tech promos (Synology, Ardes, Technopolis, etc.)
###############################################################################

elsif anyof (
  header :contains "from" [
    "synology",
    "ardes",
	  "eufy",
    "technopolis",
    "techno polis",
    "pc store",
    "pcstore",
    "pc shop",
    "pcshop",
	  "stardock software",
    "software"
  ],
  header :contains "subject" [
    "Synology",
    "Ardes",
    "Technopolis",
    "PC store",
    "PC Store",
    "PC Shop",
    "PC shop"
  ]
)
{
  fileinto "Shopping/Promotions/Tech";
  stop;
}

###############################################################################
# Shopping – Supplement promos (5% Nutrition, Predator, NitroTiger, etc.)
###############################################################################

elsif anyof (
  header :contains "from" [
    "5% nutrition",
    "predator nutrition",
    "Nitrotiger.com",
    "sila bg",
    "fitness1",
    "ostrovit",
    "fitness",
    "bodybuilding",
	  "sneak energy",
    "iHerb",
    "Sneak",
	  "Cheeky",
    "xxl nutrition",
    "nutra best"
  ],
  header :contains "subject" [
    "gym",
    "fitness",
    "supplements",
    "vitamin",
    "protein",
    "протеин",
	  "креатин",
	  "спорт"
  ]
)
{
  fileinto "Shopping/Promotions/Supps";
  stop;
}

###############################################################################
# Shopping – General promos (Amazon, eBay, Etsy, big / UAE e-com, toys, etc.)
###############################################################################

elsif anyof (

  # Big general e-commerce brands in From / Subject
  header :contains "from" [
    "amazon",
    "ebay",
    "etsy",
    "aliexpress",
    "zalando",
    "noon",
    "namshi",
    "6thstreet",
    "ounass",
    "carrefour",
    "dubai store",
    "dubai mall"
  ],

  header :contains "subject" [
    "Amazon",
    "eBay",
    "Etsy",
    "AliExpress",
    "Zalando",
    "noon",
    "Namshi",
    "6thStreet",
    "Ounass",
    "Carrefour",
    "apteka",
	  "аптека"
  ],

  # Promo language (re-using general patterns)
  header :contains "subject" [
	  "Вашето мнение относно закупуването на билети",
    "% off",
    "percent off",
    "off everything",
    "sitewide sale",
    "site-wide sale",
    "sale ends",
    "sale starts",
    "flash sale",
    "clearance",
    "last chance",
    "final hours",
    "final sale",
    "deal",
    "deals",
    "special offer",
    "offer ends",
    "offer expires",
    "limited time",
    "today only",
    "this weekend",
    "discount",
    "extra discount",
    "exclusive discount",
    "promo code",
    "promotion",
    "coupon",
    "voucher",
    "saving",
    "savings",
    "save now",
    "free shipping",
    "free delivery",
    "free gift",
	  "10%",
	  "10 %",
	  "15%",
	  "15 %",
    "20%",
    "20 %",
    "25%",
    "25 %",
    "30%",
    "30 %",
	  "35%",
	  "40%",
	  "45%",
	  "50%",
	  "55%",
	  "60%",
    "65%",
    "70%",
    "75%",
	  "80%",
	  "85%",
	  "90%"
  ],

  # Other
  header :contains "from" [
    "the entertainer",
    "thetoyshop",
    "toy shop",
    "toy store",
	  "BeatStars",
    "info@tamian.bg",
    "Antoine de My American Shop",
    "Аптеки Гален",
	  "American Shop",
	  "Albion Online",
    "Albion",
    "Sleep Cycle",
    "Epic Games",
    "Attitude Holland",
    "Aquarelle Fleurs",
    "Arua",
    "EasyLunettes",
    "Tavex",
    "Lentiamo",
    "Coffeepadsbg",
	  "Coffee",
    "Swarovski",
    "Swarovski.com",
	  "Pudgy Penguins",
    "Blickers",
    "OtterBox",
    "Perfumes from Dubai",
    "Notino",
    "Bassol Optic",
    "Ogon Design",
    "Gooloo",
    "Muziker",
    "Аптеки Афиа",
    "Figuren Shop",
    "POP MART",
    "Nintendo",
    "SNIPES",
    "UNIQLO",
    "Anker",
    "Mobico",
    "Clevetura",
    "AAWireless",
    "Ajax Systems",
    "Alcohol Armor",
    "ParfümProben",
    "Buddy&Selly",
    "LOOT Game Booster",
    "Monna",
    "4Sales",
    "SoundCloud",
    "HeliumDeploy",
    "NordVPN",
    "IconScout",
    "JARVEE",

    /* Hide My Email / newsletter senders whose From domain is
       privaterelay.appleid.com. Match the display name or the encoded
       local-part (e.g. card_at_kcard_kaufland_de_…). */
    "kaufland",
    "makeup.bg",
    "makeup_bg",
    "ozone.bg",
    "ozone_bg",
    "crazygames",
    "electromaps",
    "ridecheck",
    "klingai",
    "notify.picsart",
    "newsletter@x.com",
    "outly.it",
    "glovo",
    "gombashop",
    "tonerlx",
    "hof.bg",
    "smile.io",
    "fragrance-gems",
    "fragrancegems"

  ],
  header :contains "subject" [
    "The Entertainer",
    "TheToyShop",
    "Toy Shop",
	  "unread messages"
  ],

  /* Review requests. Pazaruvaj / Árukereső send as "Коректен магазин"
     for many shops (e.g. Elinor.bg). Also cover common review platforms.
     Do not match the bare word "review" — Apple "response to your review"
     stays in Inbox. */
  address :domain :matches "from" [
    "pazaruvaj.com",
    "*.pazaruvaj.com",
    "arukereso.com",
    "*.arukereso.com",
    "arukereso.hu",
    "*.arukereso.hu",
    "trustpilot.com",
    "*.trustpilot.com",
    "ekomi.com",
    "*.ekomi.com",
    "ekomi.de",
    "*.ekomi.de",
    "reviews.io",
    "*.reviews.io"
  ],
  header :contains "from" [
    "korektenmagazin",
    "коректен магазин",
    "pazaruvaj",
    "arukereso",
    "trustpilot",
    "ekomi",
    "reviews.io"
  ],
  header :contains "subject" [
    "доволни ли сте",
    "оценете",
    "отзив",
    "wie hat's dir gefallen",
    "jetzt produkt bewerten",
    "produkt bewerten",
    "how would you rate",
    "would you recommend",
    "rate the support",
    "leave a review",
    "leave us a review",
    "review your order",
    "review your purchase",
    "rate your order",
    "rate your purchase"
  ]
)
{
  fileinto "Shopping/Promotions/General";
  stop;
}

###############################################################################
# Keyword fallback (additive): welcome / registration / newsletter sign-up mail
# from shops that no rule above claimed. Replies stay in Inbox.
###############################################################################

if allof (
  not header :matches "subject" [
    "re:*",
    "fw:*",
    "fwd:*",
    "отн:*",
    "отг:*"
  ],
  header :contains "subject" [
    "добре дошъл",
    "добре дошли",
    "регистрирахме",
    "регистрация",
    "регистрационно",
    "бюлетин",
    "welcome to",
    "willkommen",
    "signing up",
    "thanks for joining"
  ]
)
{
  fileinto "Shopping/Promotions/General";
  stop;
}
