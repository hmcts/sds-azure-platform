project            = "sdshmcts"
location           = "uksouth"
env                = "ithc"
subscription       = "ithc"
oms_env            = "ithc"
private_ip_address = "10.143.32.132"
destinations       = ["10.143.15.250"]
vnet_rg            = "ss-ithc-network-rg"
vnet_name          = "ss-ithc-vnet"
hub                = "nonprod"
autoShutdown       = true
ssl_policy = {
  policy_type          = "Predefined"
  policy_name          = "AppGwSslPolicy20220101S"
  min_protocol_version = "TLSv1_2"
}
ssl_certificate = "wildcard-ithc-platform-hmcts-net"

key_vault_subscription        = "ba71a911-e0d6-4776-a1a6-079af1df7139"
hub_app_gw_private_ip_address = ["10.11.72.236"]
apim_appgw_backend_pool_fqdns = ["firewall-nonprodi-palo-sdsapimgmtithc.uksouth.cloudapp.azure.com"]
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
    name           = "toffee"
    custom_domain  = "toffee.ithc.platform.hmcts.net"
    dns_zone_name  = "ithc.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
    disabled_rules = {}
  },
  {
    name           = "c100-application"
    custom_domain  = "c100-application.ithc.platform.hmcts.net"
    dns_zone_name  = "ithc.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
    disabled_rules = {}
    health_path    = "/status"
    mode           = "Detection"
    global_exclusions = [
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "_c100_application_session"
      }
    ]
  },
  {
    name           = "pip-frontend"
    custom_domain  = "pip-frontend.ithc.platform.hmcts.net"
    dns_zone_name  = "ithc.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]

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
    custom_domain       = "sign-in.pip-frontend.ithc.platform.hmcts.net"
    dns_zone_name       = "ithc.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    ruleset_type        = "Microsoft_DefaultRuleSet"
    ruleset_value       = "2.1"
    host_header         = "hmctspipnonprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    shutter_app         = false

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
    custom_domain       = "staff.pip-frontend.ithc.platform.hmcts.net"
    dns_zone_name       = "ithc.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    ruleset_type        = "Microsoft_DefaultRuleSet"
    ruleset_value       = "2.1"
    host_header         = "hmctspipnonprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    shutter_app         = false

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
    name           = "cath-web"
    custom_domain  = "cath-web.ithc.platform.hmcts.net"
    dns_zone_name  = "ithc.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]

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
    custom_domain       = "sign-in.cath-web.ithc.platform.hmcts.net"
    dns_zone_name       = "demo.platform.hmcts.net"
    backend_domain      = ["hmctspipnonprod.b2clogin.com"]
    ruleset_type        = "Microsoft_DefaultRuleSet"
    ruleset_value       = "2.1"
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
    name             = "sds-api-mgmt"
    custom_domain    = "sds-api-mgmt.ithc.platform.hmcts.net"
    dns_zone_name    = "ithc.platform.hmcts.net"
    backend_domain   = ["firewall-nonprodi-palo-sdsapimgmtithc.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-ithc-platform-hmcts-net"
    cache_enabled    = "false"
  },
  {
    name           = "juror-public"
    custom_domain  = "juror-public.ithc.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    name           = "juror-bureau"
    custom_domain  = "juror.ithc.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    # Front Door permits five regex custom rules per policy; global_blocklist uses two.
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
              "20.49.168.17/32"
            ]
          }
        ]
      }
    ]
  },
  {
    product        = "juror-er-portal"
    name           = "juror-er-portal"
    custom_domain  = "juror-er.ithc.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    custom_domain  = "opal-frontend.ithc.apps.hmcts.net"
    dns_zone_name  = "ithc.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    custom_rules = [
      {
        name                           = "RateLimitDraftAccountCreation"
        priority                       = 20
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        # Provisional ITHC limit; tune against legitimate draft-creation activity.
        rate_limit_threshold           = 30

        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "RegEx"
            negation_condition = false
            match_values       = ["/opal-fines-service/draft-accounts/?(?:\\?.*)?$"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitDefendantSearch"
        priority                       = 21
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 50
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "RegEx"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/search"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitMinorCreditorSearch"
        priority                       = 22
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 50
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/minor-creditor-accounts/search"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitDefendantHistory"
        priority                       = 23
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/history"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMajorCreditorHistory"
        priority                       = 24
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/history"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMinorCreditorHistory"
        priority                       = 25
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/major-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/history"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitAddEnforcement"
        priority                       = 26
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 30
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/minor-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/enforcements"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitAddPaymentTerms"
        priority                       = 27
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 30
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/payment-terms"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitPaymentCardRequest"
        priority                       = 28
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 30
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/payment-card-request"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitAddDefendantParty"
        priority                       = 29
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/defendant-account-parties"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["POST"]
          }
        ]
      },
      {
        name                           = "RateLimitReplaceDefendantParty"
        priority                       = 30
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/defendant-account-parties/"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["PUT"]
          }
        ]
      },
      {
        name                           = "RateLimitRemoveDefendantParty"
        priority                       = 31
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/defendant-account-parties/"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["DELETE"]
          }
        ]
      },
      {
        name                           = "RateLimitUpdateDefendantAccount"
        priority                       = 32
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/[0-9]+/?(?:\\?.*)?$"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["PATCH"]
          }
        ]
      },
      {
        name                           = "RateLimitUpdateMinorCreditor"
        priority                       = 33
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "RegEx"
            negation_condition = false
            match_values       = ["/opal-fines-service/minor-creditor-accounts/[0-9]+/?(?:\\?.*)?$"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["PATCH"]
          }
        ]
      },
      {
        name                           = "RateLimitRemoveEnforcementHold"
        priority                       = 34
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 60
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/minor-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/remove-enf-hold"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["PATCH"]
          }
        ]
      },
      {
        name                           = "RateLimitConsolidatedAccounts"
        priority                       = 35
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/consolidated-accounts"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitDefendantImpositions"
        priority                       = 36
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/impositions"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitDefendantAtAGlance"
        priority                       = 37
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/at-a-glance"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitDefendantHeader"
        priority                       = 38
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/header-summary"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMajorCreditorAtAGlance"
        priority                       = 39
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/defendant-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/at-a-glance"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMajorCreditorHeader"
        priority                       = 40
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/major-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/header-summary"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMinorCreditorAtAGlance"
        priority                       = 41
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/major-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/at-a-glance"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      },
      {
        name                           = "RateLimitMinorCreditorHeader"
        priority                       = 42
        type                           = "RateLimitRule"
        action                         = "Block"
        rate_limit_duration_in_minutes = 5
        rate_limit_threshold           = 300
        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/opal-fines-service/minor-creditor-accounts/"]
          },
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values       = ["/header-summary"]
          },
          {
            match_variable     = "RequestMethod"
            operator           = "Equal"
            negation_condition = false
            match_values       = ["GET"]
          }
        ]
      }
    ]
  },
  {
    name           = "opal-rm-frontend"
    custom_domain  = "opal-rm-frontend.ithc.apps.hmcts.net"
    dns_zone_name  = "ithc.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    product        = "darts-portal"
    name           = "darts-portal"
    custom_domain  = "darts.ithc.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    custom_domain  = "darts-magistrates.ithc.apps.hmcts.net"
    dns_zone_name  = "ithc.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    name           = "hmcts-courtfines-ithc"
    custom_domain  = "courtfines-app.ithc.platform.hmcts.net"
    dns_zone_name  = "ithc.platform.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
    disabled_rules = {}
  },
  {
    product           = "pdda"
    name              = "pdda-public-display-data-aggregator"
    mode              = "Prevention"
    custom_domain     = "pdda-public-display-data-aggregator.ithc.platform.hmcts.net"
    dns_zone_name     = "ithc.platform.hmcts.net"
    backend_domain    = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    custom_domain     = "pdda-public-display-manager.ithc.platform.hmcts.net"
    dns_zone_name     = "ithc.platform.hmcts.net"
    backend_domain    = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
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
    custom_domain  = "appreg.ithc.apps.hmcts.net"
    dns_zone_name  = "ithc.apps.hmcts.net"
    backend_domain = ["firewall-nonprodi-palo-sdsithc.uksouth.cloudapp.azure.com"]
    disabled_rules = {
      SQLI = [
        "942440",
        "942430",
        "942450",
        "942110",
        "942330"
      ],
    }

    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "clientdata"
      }
    ]
  }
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
