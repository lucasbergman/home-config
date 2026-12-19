{ ... }:
{
  groups = [
    {
      name = "matrix";
      rules = [
        {
          alert = "MatrixProbeFailed";
          expr = ''probe_success{job="matrix"} == 0'';
          for = "5m";
          labels = {
            severity = "mail";
          };
          annotations = {
            summary = "Matrix HTTPS probe ({{ $labels.instance }}) failed";
            description = "Blackbox probe for {{ $labels.instance }} has been failing for 5m.";
          };
        }
        {
          alert = "MatrixCertExpiringSoon";
          expr = ''(probe_ssl_earliest_cert_expiry{job="matrix"} - time()) / 86400 < 27'';
          for = "2h";
          labels = {
            severity = "mail";
          };
          annotations = {
            summary = "Matrix TLS certificate for {{ $labels.instance }} expiring in {{ $value | printf \"%.0f\" }} days";
            description = "TLS certificate served by {{ $labels.instance }} expires in less than 27 days.";
          };
        }
        {
          alert = "MatrixCertExpiringVerySoon";
          expr = ''(probe_ssl_earliest_cert_expiry{job="matrix"} - time()) / 86400 < 5'';
          for = "1h";
          labels = {
            severity = "page";
          };
          annotations = {
            summary = "Matrix TLS certificate for {{ $labels.instance }} expiring in {{ $value | printf \"%.0f\" }} days";
            description = "TLS certificate served by {{ $labels.instance }} expires in less than 5 days.";
          };
        }
      ];
    }
  ];
}
