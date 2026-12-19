{ lib, ... }:
let
  criticalServices = [
    "dovecot.service"
    "matrix-synapse.service"
    "nebula@bergnet.service"
    "nginx.service"
    "rspamd.service"
    "unbound.service"
  ];
  criticalServicesRegex = lib.concatMapStringsSep "|" lib.escapeRegex criticalServices;
in
{
  groups = [
    {
      name = "node_health";
      rules = [
        {
          alert = "TargetDown";
          expr = "up < 1";
          for = "15m";
          labels = {
            severity = "notify";
          };
          annotations = {
            summary = "Prometheus target {{ $labels.instance }} ({{ $labels.job }}) is down";
            description = "Scrape target {{ $labels.instance }} in job {{ $labels.job }} has been unreachable for 15m.";
          };
        }
        {
          alert = "SystemdServiceDown";
          expr = ''node_systemd_unit_state{name=~`${criticalServicesRegex}`,state="active"} == 0'';
          for = "5m";
          labels = {
            severity = "mail";
          };
          annotations = {
            summary = "Service {{ $labels.name }} on {{ $labels.instance }} is down";
            description = "{{ $labels.name }} has not been in active state for 5m.";
          };
        }
        # Route Postfix outages to PagerDuty since Alertmanager sends mail via localhost:25.
        {
          alert = "SystemdServiceDown";
          expr = ''node_systemd_unit_state{name="postfix.service",state="active"} == 0'';
          for = "5m";
          labels = {
            severity = "page";
          };
          annotations = {
            summary = "Service {{ $labels.name }} on {{ $labels.instance }} is down";
            description = "{{ $labels.name }} has not been in active state for 5m.";
          };
        }
      ];
    }
  ];
}
