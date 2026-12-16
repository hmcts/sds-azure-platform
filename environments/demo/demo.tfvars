project                           = "sdshmcts"
location                          = "uksouth"
env                               = "demo"
subscription                      = "demo"
oms_env                           = "demo"
private_ip_address                = "10.51.96.133"
destinations                      = ["10.51.79.250", "10.51.95.250"]
vnet_rg                           = "ss-demo-network-rg"
vnet_name                         = "ss-demo-vnet"
hub                               = "nonprod"
autoShutdown                      = true
send_access_logs_to_log_analytics = true
ssl_policy = {
  policy_type          = "Predefined"
  policy_name          = "AppGwSslPolicy20220101S"
  min_protocol_version = "TLSv1_2"
}
ssl_certificate = "wildcard-demo-platform-hmcts-net"

key_vault_subscription        = "c68a4bed-4c3d-4956-af51-4ae164c1957c"
hub_app_gw_private_ip_address = ["10.11.72.230"]
apim_appgw_backend_pool_fqdns = ["firewall-nonprodi-palo-sdsapimgmtdemo.uksouth.cloudapp.azure.com"]
apim_appgw_min_capacity       = 1
apim_appgw_max_capacity       = 2

global_blocklist = [
  {
    name   = "DetectBrotliRequests"
    action = "Log"
    match_conditions = [
      {
        match_variable     = "RequestHeader"
        selector           = "Content-Encoding"
        operator           = "RegEx"
        negation_condition = false
        match_values       = ["(?:^|,)[[:space:]]*br[[:space:]]*(?:,|$)"]
        transforms         = ["Lowercase"]
      }
    ]
  },
  # https://techcommunity.microsoft.com/blog/azurenetworksecurityblog/addressing-cve-2026-142748-upgrade-guidance-and-azure-waf-mitigations/4580359
  {
    name   = "CVE2026142748"
    action = "Block"
    match_conditions = [
      {
        match_variable     = "RequestUri"
        operator           = "RegEx"
        negation_condition = false
        transforms         = ["UrlDecode", "Lowercase"]
        match_values       = ["([\"\\x93\\x94]|\u201c|\u201d|\uff02|%u(0022|201[cd]|ff02))\\s*(,|\uff0c|%u(002|ff0)c)\\s*(\\d|\uff10|\uff11|\uff12|\uff13|\uff14|\uff15|\uff16|\uff17|\uff18|\uff19|%u(003|ff1)\\d)+((u|%u00[57]5)?([sil]|%u00([46][9c]|[57]3))|[%&]|%u002[56])?\\s*(\\)|\uff09|%u(002|ff0)9)\\s*([\\0\\r\\n\\x85]|\u0085|\u2028|\u2029)"]
      }
    ]
  },
  # Front Door accepts one value per RegEx condition.
  {
    name   = "CVE2026142748Encoded"
    action = "Block"
    match_conditions = [
      {
        match_variable     = "RequestUri"
        operator           = "RegEx"
        negation_condition = false
        transforms         = ["UrlDecode", "Lowercase"]
        match_values       = ["([\"\\x93\\x94]|\u201c|\u201d|\uff02|%u(0022|201[cd]|ff02))\\s*(,|\uff0c|%u(002|ff0)c)\\s*(\\d|\uff10|\uff11|\uff12|\uff13|\uff14|\uff15|\uff16|\uff17|\uff18|\uff19|%u(003|ff1)\\d)+((u|%u00[57]5)?([sil]|%u00([46][9c]|[57]3))|[%&]|%u002[56])?\\s*(\\)|\uff09|%u(002|ff0)9)\\s*%u(000[0ad]|0085|202[89])"]
      }
    ]
  }
]

frontends = [
  {
    name             = "sds-api-mgmt"
    custom_domain    = "sds-api-mgmt.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsapimgmtdemo.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"
    cache_enabled    = "false"
  },
  {
    name                = "portal-demo"
    mode                = "Prevention"
    custom_domain       = "portal-demo.pre-recorded-evidence.justice.gov.uk"
    dns_zone_name       = "pre-recorded-evidence.justice.gov.uk"
    backend_domain      = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name    = "portal-demo-pre-recorded-evidence-justice-gov-uk"
    disabled_rules      = {}
    health_path         = "/SignIn?ReturnUrl=%2F"
    health_protocol     = "Https"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = "false"
    shutter_app         = true

    disabled_rules = {
      SQLI = [
        "942440",
        "942450",
      ],
      RCE = [
        "932100",
        "932110",
        "932115",
      ],
    }

    custom_rules = [
      {
        name     = "CountryMatchWhitelist"
        enabled  = true
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "GeoMatch"
            negation_condition = true
            match_values = [
              "GB"
            ]
          }
        ]
      }
    ]
  },
  {
    product          = "toffee"
    name             = "toffee"
    custom_domain    = "toffee.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"
  },
  {
    product          = "pip"
    name             = "pip-frontend"
    custom_domain    = "pip-frontend.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"

    managed_rulesets = [
      {
        ruleset_type  = "Microsoft_BotManagerRuleSet"
        ruleset_value = "1.1"
        action        = "Block"

        rule_group_override = [
          {
            rule_group_name = "UnknownBots"

            rules = [
              {
                rule_id = "Bot300200"
                enabled = true
                action  = "Block"
              },
              {
                rule_id = "Bot300300"
                enabled = true
                action  = "Block"
              }
            ]
          }
        ]
      },
      {
        ruleset_type  = "Microsoft_DefaultRuleSet"
        ruleset_value = "2.1"

        disabled_rules_action = "AnomalyScoring"
        disabled_rules = {
          General = [
            "200002",
            "200003"
          ],
          PROTOCOL-ENFORCEMENT = [
            "920120"
          ]
        }

        global_exclusions = [
          ## Open ID response parameters
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "code"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "state"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "formCookie"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "listTypeSensitivityCookie"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "thirdPartySubscriberCookie"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "listSearchConfigCookie"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "session"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "dtSa"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "court-and-tribunal-hearings-cookie-preferences"
          },
          {
            match_variable = "QueryStringArgNames"
            operator       = "Equals"
            selector       = "iss"
          },
          {
            match_variable = "QueryStringArgNames"
            operator       = "Equals"
            selector       = "code"
          },
          {
            match_variable = "QueryStringArgNames"
            operator       = "Equals"
            selector       = "error_description"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "subscriptions"
          },
          {
            match_variable = "RequestCookieNames"
            operator       = "Equals"
            selector       = "connect.sid"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "english-caution-message"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "welsh-caution-message"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "english-no-list-message"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "welsh-no-list-message"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "destinationUrl"
          },
          {
            match_variable = "RequestBodyPostArgNames"
            operator       = "Equals"
            selector       = "tokenUrl"
          }
        ]
      }
    ]
  },
  {
    name                = "pip-frontend-b2c-sign-in"
    custom_domain       = "sign-in.pip-frontend.demo.platform.hmcts.net"
    dns_zone_name       = "demo.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    host_header         = "hmctspipnonprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    shutter_app         = false

    ruleset_type  = "Microsoft_DefaultRuleSet"
    ruleset_value = "2.1"

    disabled_rules = {}
    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "diags"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "post_logout_redirect_uri"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "StartsWith"
        selector       = "x-ms-cpim-"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.name"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.scripts"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "dtSa"
      }
    ]
  },
  {
    name                = "pip-frontend-b2c-staff"
    custom_domain       = "staff.pip-frontend.demo.platform.hmcts.net"
    dns_zone_name       = "demo.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    host_header         = "hmctspipnonprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    shutter_app         = false

    ruleset_type  = "Microsoft_DefaultRuleSet"
    ruleset_value = "2.1"

    disabled_rules = {}
    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "diags"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "post_logout_redirect_uri"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "StartsWith"
        selector       = "x-ms-cpim-"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.name"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.scripts"
      }
    ]
  },
  {
    name             = "cath-web"
    custom_domain    = "cath-web.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"

    ruleset_type  = "Microsoft_DefaultRuleSet"
    ruleset_value = "2.1"

    disabled_rules_action = "AnomalyScoring"
    disabled_rules = {
      General = [
        "200002",
        "200003"
      ],
      PROTOCOL-ENFORCEMENT = [
        "920120"
      ]
    }

    global_exclusions = [
      ## Open ID response parameters
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "code"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "state"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "formCookie"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "session"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "dtSa"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "court-and-tribunal-hearings-cookie-preferences"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "cookie_policy"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "iss"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "code"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "error_description"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "subscriptions"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "connect.sid"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "english-caution-message"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "welsh-caution-message"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "english-no-list-message"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "welsh-no-list-message"
      }
    ]
  },
  {
    name                = "cath-web-b2c-sign-in"
    custom_domain       = "sign-in.cath-web.demo.platform.hmcts.net"
    dns_zone_name       = "demo.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    host_header         = "hmctspipnonprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    shutter_app         = false

    ruleset_type  = "Microsoft_DefaultRuleSet"
    ruleset_value = "2.1"

    disabled_rules = {}
    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "redirect_uri"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "diags"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "post_logout_redirect_uri"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "StartsWith"
        selector       = "x-ms-cpim-"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.name"
      },
      {
        match_variable = "RequestBodyJsonArgNames"
        operator       = "Contains"
        selector       = "entries.scripts"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "dtSa"
      },
    ]
  },
  {
    product          = "c100"
    name             = "c100-application"
    custom_domain    = "c100-application.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"
  },
  {
    product          = "pre"
    name             = "pre-portal"
    custom_domain    = "pre-portal.demo.platform.hmcts.net"
    dns_zone_name    = "demo.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-demo-platform-hmcts-net"
    cache_enabled    = "false"

    disabled_rules = {
      SQLI = [
        "942200",
        "942370",
        "942260",
        "942340",
        "942440",
        "942450",
        "942430",
      ],
      RCE = [
        "932100",
        "932110",
        "932115",
      ],
    }

    custom_rules = [
      {
        name     = "CountryMatchWhitelist"
        enabled  = true
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "GeoMatch"
            negation_condition = true
            match_values = [
              "GB"
            ]
          }
        ]
      }
    ]

  },
  {
    product        = "darts-portal"
    name           = "darts-portal"
    custom_domain  = "darts.demo.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    mode           = "Prevention"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"

    global_exclusions = [
      ## Open ID response parameters
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "code"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "error_description"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "darts_session"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "cookie_policy"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "user_ids"
      },
    ]
  },
  {
    product        = "darts-magistrates-portal"
    name           = "darts-magistrates-portal"
    custom_domain  = "darts-magistrates.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    mode           = "Prevention"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"

    global_exclusions = [
      ## Open ID response parameters
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "code"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "error_description"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "darts_session"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "cookie_policy"
      },
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "user_ids"
      },
    ]
  },
  {
    product        = "juror-public"
    name           = "juror-public"
    custom_domain  = "juror-public.demo.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    mode           = "Prevention"
    disabled_rules = {
      SQLI = [
        "942100",
        "942110",
        "942120",
        "942150",
        "942180",
        "942190",
        "942200",
        "942210",
        "942230",
        "942240",
        "942260",
        "942310",
        "942340",
        "942380",
        "942390",
        "942400",
        "942410",
        "942430",
        "942440",
        "942450"
      ],
      RCE = [
        "932100",
        "932105",
        "932110",
        "932115",
        "932150"
      ],
    }
  },
  {
    product        = "juror-bureau"
    name           = "juror-bureau"
    custom_domain  = "juror.demo.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    mode           = "Prevention"
    disabled_rules = {
      SQLI = [
        "942100",
        "942110",
        "942120",
        "942150",
        "942180",
        "942190",
        "942200",
        "942210",
        "942230",
        "942240",
        "942260",
        "942310",
        "942340",
        "942360",
        "942361",
        "942370",
        "942380",
        "942390",
        "942400",
        "942410",
        "942430",
        "942440",
        "942450"
      ],
      RCE = [
        "932100",
        "932105",
        "932110",
        "932115",
        "932150"
      ],
      LFI = [
        "930110"
      ],
    }
    global_exclusions = [
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "dtSa"
      }
    ]
    custom_rules = [
      {
        name     = "IPMatchWhitelist"
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "IPMatch"
            negation_condition = true
            match_values = [
              "20.26.11.71/32",
              "20.26.11.108/32",
              "20.49.214.199/32",
              "20.49.214.228/32",
              "20.58.23.145/32",
              "51.149.249.0/27",
              "51.149.249.32/27",
              "51.149.250.0/23",
              "128.77.75.64/26",
              "194.33.192.0/24",
              "194.33.196.0/24",
              "194.33.200.0/21",
              "194.33.216.0/23",
              "194.33.218.0/24",
              "194.33.248.0/24",
              "194.33.249.0/24",
              "195.59.75.0/24",
              #Prod Hubs
              "20.50.108.242/32",
              "20.50.109.148/32",
              #NonProd Hubs
              "20.49.168.141/32",
              "20.49.168.17/32",
              #Liam Murray 
              "147.161.167.2/32",
              #Chiren Makwana
              "81.111.92.6/32"
            ]
          }
        ]
      }
    ]
  },
  {
    product        = "juror-er-portal"
    name           = "juror-er-portal"
    custom_domain  = "juror-er.demo.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    mode           = "Prevention"
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450",
        "942120"
      ],
    }
    custom_rules = [
      {
        name     = "IPMatchWhitelist"
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "IPMatch"
            negation_condition = true
            match_values = [
              "20.26.11.71/32",
              "20.26.11.108/32",
              "20.49.214.199/32",
              "20.49.214.228/32",
              "20.58.23.145/32",
              "51.149.249.0/27",
              "51.149.249.32/27",
              "51.149.250.0/23",
              "128.77.75.64/26",
              "194.33.192.0/24",
              "194.33.196.0/24",
              "194.33.200.0/21",
              "194.33.216.0/23",
              "194.33.218.0/24",
              "194.33.248.0/24",
              "194.33.249.0/24",
              "195.59.75.0/24",
              #Prod Hubs
              "20.50.108.242/32",
              "20.50.109.148/32",
              #NonProd Hubs
              "20.49.168.141/32",
              "20.49.168.17/32",
            ]
          }
        ]
      }
    ]
  },
  {
    name           = "opal-frontend"
    custom_domain  = "opal-frontend.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450"
      ],
    }
    global_exclusions = [
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "clientdata"
      }
    ]
  },
  {
    name           = "opal-rm-frontend"
    custom_domain  = "opal-rm-frontend.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450",
        "942120"
      ],
    }
    global_exclusions = []
  },
  {
    name           = "opal-frontend-r1c"
    custom_domain  = "opal-frontend-r1c.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450"
      ],
    }
    global_exclusions = [
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "clientdata"
      }
    ]
  },
  {
    name           = "opal-rm-frontend-r1c"
    custom_domain  = "opal-rm-frontend-r1c.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450",
        "942120"
      ],
    }
    global_exclusions = []
  },
  {
    name           = "hmcts-courtfines-demo"
    custom_domain  = "courtfines-app.demo.platform.hmcts.net"
    mode           = "Prevention"
    dns_zone_name  = "demo.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    disabled_rules = {}
  },
  {
    product           = "pdda"
    name              = "pdda-public-display-data-aggregator"
    mode              = "Prevention"
    custom_domain     = "pdda-public-display-data-aggregator.demo.platform.hmcts.net"
    dns_zone_name     = "demo.platform.hmcts.net"
    backend_domain    = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    global_exclusions = []
    custom_rules = [
      {
        name     = "IPMatchWhitelist"
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "IPMatch"
            negation_condition = true
            match_values = [
              "128.77.75.64/26",
              "194.33.248.0/24",
              "194.33.249.0/24",
              "51.149.249.0/27",
              "51.149.249.32/27",
              #NonProd Hub IPs for Dynatrace Monitoring
              "20.49.168.141/32",
              "20.49.168.17/32"
            ]
          }
        ]
      }
    ]
  },
  {
    product           = "pdda"
    name              = "pdda-public-display-manager"
    mode              = "Prevention"
    custom_domain     = "pdda-public-display-manager.demo.platform.hmcts.net"
    dns_zone_name     = "demo.platform.hmcts.net"
    backend_domain    = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    global_exclusions = []
    custom_rules = [
      {
        name     = "IPMatchWhitelist"
        priority = 1
        type     = "MatchRule"
        action   = "Block"
        match_conditions = [
          {
            match_variable     = "RemoteAddr"
            operator           = "IPMatch"
            negation_condition = true
            match_values = [
              "128.77.75.64/26",
              "194.33.248.0/24",
              "194.33.249.0/24",
              "51.149.249.0/27",
              "51.149.249.32/27",
              #NonProd Hub IPs for Dynatrace Monitoring
              "20.49.168.141/32",
              "20.49.168.17/32"
            ]
          }
        ]
      }
    ]
  },
  {
    name           = "appreg"
    custom_domain  = "appreg.demo.apps.hmcts.net"
    dns_zone_name  = "demo.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsdemoappgateway.uksouth.cloudapp.azure.com"]
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450",
        "942110",
        "942330",
        "942340"
      ],
    }

    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "clientdata"
      }
    ]
  },
]

apim_appgw_exclusions = [
  {
    match_variable = "RequestArgNames"
    operator       = "Equals"
    selector       = "iss"
  },
  {
    match_variable = "RequestArgNames"
    operator       = "Contains"
    selector       = "prl-document-api"
  }
]

disable_trusted_service_connectivity = true
