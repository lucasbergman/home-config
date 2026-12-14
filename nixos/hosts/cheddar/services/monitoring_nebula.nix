{ lib, ... }:
let
  mkRates =
    {
      name,
      counter,
      aggregate ? lib.trivial.id,
    }:
    [
      {
        record = name;
        expr = aggregate counter;
      }
    ]
    ++
      builtins.map
        (rate: {
          record = "${name}:rate${rate}";
          expr = aggregate "rate(${counter}[${rate}])";
        })
        [
          "5m"
          "15m"
          "1h"
        ];

  mkGauge =
    { name, expr }:
    [
      {
        record = name;
        inherit expr;
      }
    ];
in
{
  groups = [
    {
      name = "nebula";
      rules = builtins.concatLists [
        # Certificate & tunnel state (gauges)
        (mkGauge {
          name = "nebula:cert_expiry_days";
          expr = "nebula_certificate_ttl_seconds / 60 / 60 / 24";
        })
        (mkGauge {
          name = "nebula:hostmap:hosts";
          expr = "nebula_hostmap_main_hosts";
        })
        (mkGauge {
          name = "nebula:hostmap:pending_hosts";
          expr = "nebula_hostmap_pending_hosts";
        })
        (mkGauge {
          name = "nebula:firewall:conntrack";
          expr = "nebula_firewall_conntrack_count";
        })

        # Message traffic and errors
        (mkRates {
          name = "nebula:messages:rx";
          counter = "nebula_messages_rx_message";
        })
        (mkRates {
          name = "nebula:messages:tx";
          counter = "nebula_messages_tx_message";
        })
        (mkRates {
          name = "nebula:messages:rx_errors";
          counter = "nebula_messages_rx_recv_error";
        })
        (mkRates {
          name = "nebula:messages:tx_errors";
          counter = "nebula_messages_tx_recv_error";
        })
        (mkRates {
          name = "nebula:messages:rx_invalid";
          counter = "nebula_messages_rx_invalid";
        })

        # Handshakes and UDP drops
        (mkRates {
          name = "nebula:handshakes:initiated";
          counter = "nebula_handshake_manager_initiated";
        })
        (mkRates {
          name = "nebula:handshakes:timed_out";
          counter = "nebula_handshake_manager_timed_out";
        })
        (mkRates {
          name = "nebula:udp:tx_dropped";
          counter = "nebula_udp_tx_dropped";
        })
        (mkRates {
          name = "nebula:udp:rx_drops";
          counter = "nebula_udp_0_drops";
        })

        # Alerts
        [
          {
            alert = "NebulaCertExpiringSoon";
            expr = "nebula:cert_expiry_days < 30";
            labels = {
              severity = "mail";
            };
            annotations = {
              summary = "Nebula cert on {{ $labels.instance }} expiring soon";
              description = "Nebula certificate on {{ $labels.instance }} expires in {{ $value | printf \"%.1f\" }} days";
            };
          }
          {
            alert = "NebulaCertExpiringVerySoon";
            expr = "nebula:cert_expiry_days < 5";
            labels = {
              severity = "page";
            };
            annotations = {
              summary = "Nebula cert on {{ $labels.instance }} expiring very soon";
              description = "Nebula certificate on {{ $labels.instance }} expires in {{ $value | printf \"%.1f\" }} days";
            };
          }
        ]
      ];
    }
  ];
}
