project            = "sdshmcts"
location           = "uksouth"
env                = "prod"
subscription       = "prod"
oms_env            = "prod"
private_ip_address = "10.144.32.132"
destinations       = ["10.144.15.250", "10.144.31.250"]
vnet_rg            = "ss-prod-network-rg"
vnet_name          = "ss-prod-vnet"
shutter_rg         = "sds-platform-prod-rg"
cdn_sku            = "Standard_Verizon"
hub                = "prod"
apim_sku_name      = "Premium"
sku_tier           = "Standard"
sku_size           = "Standard"
ssl_policy = {
  policy_type          = "Predefined"
  policy_name          = "AppGwSslPolicy20220101S"
  min_protocol_version = "TLSv1_2"
}
ssl_certificate = "wildcard-platform-hmcts-net"

key_vault_subscription        = "5ca62022-6aa2-4cee-aaa7-e7536c8d566c"
hub_app_gw_private_ip_address = ["10.11.8.200"]
apim_appgw_backend_pool_fqdns = ["firewall-prod-int-palo-sdsapimgmtprod.uksouth.cloudapp.azure.com"]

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
    name           = "dts-legacy-apps---certificatedbailiffs"
    mode           = "Detection" #detection config set and PR raised 20 Dec 2021
    custom_domain  = "waf.certificatedbailiffs.justice.gov.uk"
    dns_zone_name  = "certificatedbailiffs.justice.gov.uk"
    backend_domain = ["dualstack.certi-loadb-q2s48nuaqsc6-1478330638.eu-west-2.elb.amazonaws.com"]
    shutter_app    = false
  },
  {
    name           = "dts-legacy-apps---civilappeals-casetracker"
    mode           = "Detection" #detection config set and PR raised 20 Dec 2021
    custom_domain  = "waf.casetracker.justice.gov.uk"
    dns_zone_name  = "casetracker.justice.gov.uk"
    backend_domain = ["dualstack.civil-loadb-qvbu457dp1b-1835055660.eu-west-2.elb.amazonaws.com"]
    shutter_app    = false
  },
  {
    name           = "dts-legacy-apps---courtfines"
    mode           = "Detection" #detection config set and PR raised 20 Dec 2021
    custom_domain  = "waf.courtfines.direct.gov.uk"
    dns_zone_name  = "courtfines.direct.gov.uk"
    backend_domain = ["dualstack.court-loadb-8mcola2l2by0-173012739.eu-west-2.elb.amazonaws.com"]
    shutter_app    = false
  },
  {
    name           = "dts-legacy-apps---immigration-appeals-iacfees"
    mode           = "Detection" #detection config set and PR raised 20 Dec 2021
    custom_domain  = "waf.immigrationappealsonline.justice.gov.uk"
    dns_zone_name  = "immigrationappealsonline.justice.gov.uk"
    backend_domain = ["dualstack.iacfees-p-elbhmcts-6jxi2y1j3cgc-1579084157.eu-west-1.elb.amazonaws.com"]
    shutter_app    = false
  },
  {
    name              = "dts-legacy-apps---redirect-service"
    mode              = "Detection" #detection config set and PR raised 20 Dec 2021
    custom_domain     = "proxywaf.digital.justice.gov.uk"
    dns_zone_name     = "digital.justice.gov.uk"
    backend_domain    = ["52.30.196.9"]
    shutter_app       = false
    hosted_externally = true
  },
  {
    name             = "court-tribunal-hearings"
    custom_domain    = "www.court-tribunal-hearings.service.gov.uk"
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-platform-hmcts-net"
    dns_zone_name    = "court-tribunal-hearings.service.gov.uk"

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

    custom_rules = [
      {
        name     = "RateLimitGeneralPages"
        priority = 20
        type     = "RateLimitRule"

        action                         = "Block"
        rate_limit_duration_in_minutes = 1
        rate_limit_threshold           = 350

        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = false
            match_values = [
              "/",
              "/home",
              "/view-option",
              "/search",
              "/alphabetical-search",
              "/summary-of-publications",
              "/sign-in",
              "/create-media-account",
              "/cookie-policy",
              "/accessibility-statement"
            ]
          }
        ]
      },
      {
        name     = "RateLimitAllOtherPages"
        priority = 30
        type     = "RateLimitRule"

        action                         = "Block"
        rate_limit_duration_in_minutes = 1
        rate_limit_threshold           = 300

        match_conditions = [
          {
            match_variable     = "RequestUri"
            operator           = "Contains"
            negation_condition = true
            match_values = [
              "/",
              "/home",
              "/view-option",
              "/search",
              "/alphabetical-search",
              "/summary-of-publications",
              "/sign-in",
              "/cookie-policy",
              "/accessibility-statement"
            ]
          }
        ]
      }
    ]
  },
  {
    name                = "court-tribunal-hearings-b2c-sign-in"
    custom_domain       = "sign-in.court-tribunal-hearings.service.gov.uk"
    dns_zone_name       = "court-tribunal-hearings.service.gov.uk"
    backend_domain      = ["hmctspipprod.b2clogin.com"]
    host_header         = "hmctspipprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    certificate_name    = "wildcard-court-tribunal-hearings-service-gov-uk"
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
    name                = "court-tribunal-hearings-b2c-staff"
    custom_domain       = "staff.court-tribunal-hearings.service.gov.uk"
    dns_zone_name       = "court-tribunal-hearings.service.gov.uk"
    backend_domain      = ["hmctspipprod.b2clogin.com"]
    host_header         = "hmctspipprod.b2clogin.com"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = false
    certificate_name    = "wildcard-court-tribunal-hearings-service-gov-uk"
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
    name             = "toffee"
    custom_domain    = "toffee.platform.hmcts.net"
    dns_zone_name    = "platform.hmcts.net"
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-platform-hmcts-net"
    disabled_rules   = {}
  },
  {
    name             = "pre-portal"
    custom_domain    = "pre-portal.platform.hmcts.net"
    dns_zone_name    = "platform.hmcts.net"
    shutter_app      = false
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-platform-hmcts-net"
    disabled_rules = {
      SQLI = [
        "942200",
        "942370",
        "942260",
        "942340",
        "942440",
        "942450",
        "942110",
        "942430",
      ],
    }
  },
  {
    name             = "sds-api-mgmt"
    custom_domain    = "sds-api-mgmt.platform.hmcts.net"
    dns_zone_name    = "platform.hmcts.net"
    shutter_app      = false
    backend_domain   = ["firewall-prod-int-palo-sdsapimgmtprod.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-platform-hmcts-net"
    cache_enabled    = "false"
  },
  {
    name             = "c100-application"
    custom_domain    = "c100-application.platform.hmcts.net"
    dns_zone_name    = "platform.hmcts.net"
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-platform-hmcts-net"
    shutter_app      = false
    health_path      = "/status"
    mode             = "Detection"
    global_exclusions = [
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "_c100_application_session"
      }
    ]
  },
  {
    name             = "portal"
    mode             = "Prevention"
    custom_domain    = "portal.pre-recorded-evidence.justice.gov.uk"
    dns_zone_name    = "pre-recorded-evidence.justice.gov.uk"
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "www-portal-pre-recorded-evidence-justice-gov-uk"
    shutter_app      = false
    cache_enabled    = "false"
    disabled_rules = {
      SQLI = [
        "942110",
        "942200",
        "942370",
        "942260",
        "942340",
        "942440",
        "942450",
        "942430",
      ],
    },
    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "code"
      }
    ],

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
    name             = "juror-public"
    custom_domain    = "reply-jury-summons.service.gov.uk"
    dns_zone_name    = "reply-jury-summons.service.gov.uk"
    backend_domain   = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    certificate_name = "reply-jury-summons-service-gov-uk"
    cache_enabled    = "false"
    mode             = "Prevention"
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
    custom_domain  = "juror.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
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
              #Prod Hub IPs for Dynatrace Monitoring
              "20.50.108.242/32",
              "20.50.109.148/32"
            ]
          }
        ]
      }
    ]
  },
  {
    product        = "juror-er-portal"
    name           = "juror-er-portal"
    custom_domain  = "juror-er.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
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
  },
  {
    name          = "ejudiciary-home"
    custom_domain = "home.ejudiciary.net"
    dns_zone_name = "ejudiciary.net"
    shutter_app   = false
    redirect      = "judiciary.sharepoint.com"
  },
  {
    name             = "ejudiciary-home-apex"
    custom_domain    = "ejudiciary.net"
    dns_zone_name    = "ejudiciary.net"
    shutter_app      = false
    redirect         = "judiciary.sharepoint.com"
    certificate_name = "ejudiciary-net"
  },
  {
    name          = "ejudiciary-home-www"
    custom_domain = "www.ejudiciary.net"
    dns_zone_name = "ejudiciary.net"
    shutter_app   = false
    redirect      = "judiciary.sharepoint.com"
  },
  {
    name          = "sds-sandbox-build"
    custom_domain = "sds-sandbox-build.platform.hmcts.net"
    dns_zone_name = "platform.hmcts.net"
    shutter_app   = false
    redirect      = "sds-sandbox-build.hmcts.net"
  },
  {
    name          = "static-sds-sandbox-build"
    custom_domain = "static-sds-sandbox-build.platform.hmcts.net"
    dns_zone_name = "platform.hmcts.net"
    shutter_app   = false
    redirect      = "static-sds-sandbox-build.hmcts.net"
  },
  {
    name          = "sds-build"
    custom_domain = "sds-build.platform.hmcts.net"
    dns_zone_name = "platform.hmcts.net"
    shutter_app   = false
    redirect      = "sds-build.hmcts.net"
  },
  {
    product        = "darts-portal"
    name           = "darts-portal"
    custom_domain  = "darts.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    mode           = "Prevention"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"

    global_exclusions = [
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
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "dtSa"
      },
    ]
  },
  {
    product           = "pdda"
    name              = "pdda-public-display-data-aggregator"
    mode              = "Prevention"
    custom_domain     = "pdda-public-display-data-aggregator.platform.hmcts.net"
    dns_zone_name     = "platform.hmcts.net"
    backend_domain    = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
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
              #Prod Hub IPs for Dynatrace Monitoring
              "20.50.108.242/32",
              "20.50.109.148/32"
            ]
          }
        ]
      }
    ]
  },
  {
    product        = "pdda"
    name           = "pdda-public-display-manager"
    mode           = "Prevention"
    custom_domain  = "pdda-public-display-manager.platform.hmcts.net"
    dns_zone_name  = "platform.hmcts.net"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    global_exclusions = [
      {
        match_variable = "QueryStringArgNames"
        operator       = "Equals"
        selector       = "code"
      }
    ],
    custom_rules = [
      {
        name     = "IPMatchWhitelist"
        priority = 1
        type     = "MatchRule"
        action   = "Allow"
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
              "20.58.23.145/32",
              #Prod Hub IPs for Dynatrace Monitoring
              "20.50.108.242/32",
              "20.50.109.148/32"
            ]
          }
        ]
      }
    ]
  },
  {
    name                = "hmcts-courtfines"
    mode                = "Prevention"
    custom_domain       = "courtfines.justice.gov.uk"
    dns_zone_name       = "courtfines.justice.gov.uk"
    backend_domain      = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    disabled_rules      = {}
    cipher_suite_policy = "TLS12_2023"

    global_exclusions = [
      {
        match_variable = "RequestCookieNames"
        operator       = "Contains"
        selector       = "_csrf"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Contains"
        selector       = "hmctsCourtFines"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Contains"
        selector       = "_csrf"
      },
    ]
  },
  {
    name           = "opal-frontend"
    custom_domain  = "opal-frontend.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    shutter_app    = true
    disabled_rules = {}
    global_exclusions = [
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "code"
      },
      {
        match_variable = "RequestBodyPostArgNames"
        operator       = "Equals"
        selector       = "clientdata"
      },
      {
        match_variable = "RequestCookieNames"
        operator       = "Equals"
        selector       = "opal-session"
      }
    ]
  },
  {
    name              = "opal-rm-frontend"
    custom_domain     = "opal-rm-frontend.apps.hmcts.net"
    dns_zone_name     = "apps.hmcts.net"
    backend_domain    = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    cache_enabled     = "false"
    shutter_app       = true
    disabled_rules    = {}
    global_exclusions = []
  },
  {
    name           = "appreg"
    custom_domain  = "appreg.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-prod-int-palo-sdsprod.uksouth.cloudapp.azure.com"]
    cache_enabled  = "false"
    shutter_app    = false
    managed_rulesets = [
      {
        ruleset_type          = "Microsoft_DefaultRuleSet"
        ruleset_value         = "2.1"
        action                = "Block"
        disabled_rules_action = "AnomalyScoring"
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
      }
    ]
  },
]

traffic_manager_profiles = {
  ss-prod-mailrelay-tm = {
    protocol               = "TCP",
    port                   = "587",
    relative_name          = "ss-prod-mailrelay",
    resource_group_name    = "ss-prod-network-rg",
    traffic_routing_method = "Weighted",
    ttl                    = "180"
    endpoints = {
      fw-uksouth-prod-int-palo-mailrelay0-pip = {
        target_resource_id = "/subscriptions/0978315c-75fe-4ada-9d11-1eb5e0e0b214/resourceGroups/hmcts-hub-prod-int/providers/Microsoft.Network/publicIPAddresses/fw-uksouth-prod-int-palo-mailrelay0-pip",
        weight             = 50
        priority           = 2
      },
      fw-uksouth-prod-int-palo-mailrelay1-pip = {
        profile_name        = "ss-prod-mailrelay-tm",
        resource_group_name = "ss-prod-network-rg",
        target_resource_id  = "/subscriptions/0978315c-75fe-4ada-9d11-1eb5e0e0b214/resourceGroups/hmcts-hub-prod-int/providers/Microsoft.Network/publicIPAddresses/fw-uksouth-prod-int-palo-mailrelay1-pip",
        weight              = 1
      }
    }
  }
}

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

additional_shutter_apps = [
  {
    name          = "tools-atlassian"
    shutter_app   = true
    custom_domain = "tools.hmcts.net"
    dns_zone_name = "hmcts.net"
  },
  {
    name          = "tools-atlassian-prp"
    shutter_app   = true
    custom_domain = "tools.prp.hmcts.net"
    dns_zone_name = "hmcts.net"
  },
  {
    name          = "tools-atlassian-staging"
    shutter_app   = true
    custom_domain = "staging.tools.hmcts.net"
    dns_zone_name = "hmcts.net"
  }
]

apim_custom_nsg_rules = {
  crime-portal-prod = {
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    source_address_prefix      = "10.24.246.16/28"
    destination_port_ranges    = ["80", "443"]
    destination_address_prefix = "*"
  }
}
