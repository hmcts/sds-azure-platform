project            = "sdshmcts"
location           = "uksouth"
env                = "sbox"
subscription       = "sbox"
oms_env            = "sandbox"
private_ip_address = "10.140.32.132"
destinations       = ["10.140.15.250", "10.140.31.250"]
vnet_rg            = "ss-sbox-network-rg"
vnet_name          = "ss-sbox-vnet"
shutter_rg         = "sds-platform-sbox-rg"
cdn_sku            = "Standard_Verizon"
sku_tier           = "Free"
sku_size           = "Free"
autoShutdown       = true

ssl_policy = {
  policy_type          = "Predefined"
  policy_name          = "AppGwSslPolicy20220101S"
  min_protocol_version = "TLSv1_2"
}
ssl_certificate = "wildcard-sandbox-platform-hmcts-net"

key_vault_subscription        = "a8140a9e-f1b0-481f-a4de-09e2ee23f7ab"
hub_app_gw_private_ip_address = ["10.10.200.222"]
apim_appgw_backend_pool_fqdns = ["firewall-sbox-int-palo-sdsapimgmt.uksouth.cloudapp.azure.com"]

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

    name                = "toffee"
    shutter_app         = true
    dns_zone_name       = "sandbox.platform.hmcts.net"
    custom_domain       = "toffee.sandbox.platform.hmcts.net"
    certificate_name    = "wildcard-sandbox-platform-hmcts-net"
    backend_domain      = ["firewall-sbox-int-palo-sdssbox.uksouth.cloudapp.azure.com"]
    disabled_rules      = {}
    hsts_header_enabled = "true"
  },
  {
    product          = "sds-api-mgmt"
    name             = "sds-api-mgmt"
    shutter_app      = false
    custom_domain    = "sds-api-mgmt.sandbox.platform.hmcts.net"
    dns_zone_name    = "sandbox.platform.hmcts.net"
    backend_domain   = ["firewall-sbox-int-palo-sdsapimgmt.uksouth.cloudapp.azure.com"]
    certificate_name = "wildcard-sandbox-platform-hmcts-net"
    cache_enabled    = "false"
  },
  {
    name                = "portal-sbox"
    mode                = "Prevention"
    custom_domain       = "portal-sbox.pre-recorded-evidence.justice.gov.uk"
    dns_zone_name       = "pre-recorded-evidence.justice.gov.uk"
    backend_domain      = ["pre-sbox.powerappsportals.com"]
    certificate_name    = "portal-sbox-pre-recorded-evidence-justice-gov-uk"
    shutter_app         = false
    health_path         = "/SignIn?ReturnUrl=%2F"
    health_protocol     = "Https"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = "false"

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
    name                = "pre-portal"
    mode                = "Prevention"
    custom_domain       = "pre-portal.sandbox.platform.hmcts.net"
    dns_zone_name       = "sandbox.platform.hmcts.net"
    backend_domain      = ["firewall-sbox-int-palo-sdssbox.uksouth.cloudapp.azure.com"]
    certificate_name    = "wildcard-sandbox-platform-hmcts-net"
    shutter_app         = false
    health_protocol     = "Https"
    forwarding_protocol = "HttpsOnly"
    cache_enabled       = "false"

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
    name           = "darts-portal"
    custom_domain  = "darts.sandbox.apps.hmcts.net"
    dns_zone_name  = "apps.hmcts.net"
    backend_domain = ["firewall-sbox-int-palo-sdssbox.uksouth.cloudapp.azure.com"]
    disabled_rules = {}
    shutter_app    = false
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
    name           = "pip-frontend"
    custom_domain  = "pip-frontend.sandbox.platform.hmcts.net"
    dns_zone_name  = "sandbox.platform.hmcts.net"
    backend_domain = ["firewall-sbox-int-palo-sdssbox.uksouth.cloudapp.azure.com"]
    shutter_app    = false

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
]

additional_shutter_apps = [
  {
    name          = "opal-frontend"
    custom_domain = "opal-frontend.sandbox.apps.hmcts.net"
    dns_zone_name = "sandbox.apps.hmcts.net"
  },
  {
    name          = "opal-rm-frontend"
    custom_domain = "opal-rm-frontend.sandbox.apps.hmcts.net"
    dns_zone_name = "sandbox.apps.hmcts.net"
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
