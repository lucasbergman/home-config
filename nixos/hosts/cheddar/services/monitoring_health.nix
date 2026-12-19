{ ... }:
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
      ];
    }
  ];
}
