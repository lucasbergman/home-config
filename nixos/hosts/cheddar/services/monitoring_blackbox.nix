{ ... }:
{
  modules = {
    matrix_https = {
      prober = "http";
      timeout = "5s";
      http = {
        fail_if_not_ssl = true;
        fail_if_body_not_matches_regexp = [ ''"versions"'' ];
      };
    };
    http_head_fast_2xx = {
      prober = "http";
      timeout = "5s";
      http = {
        method = "HEAD";
        fail_if_not_ssl = true;
      };
    };
    smtp_starttls = {
      prober = "tcp";
      timeout = "5s";
      tcp = {
        query_response = [
          { expect = "^220 .* ESMTP"; }
          { send = "EHLO cheddar.bergmans.us\r"; }
          { expect = "^250-STARTTLS"; }
          { expect = "^250 "; }
          { send = "STARTTLS\r"; }
          { expect = "^220"; }
          { starttls = true; }
          { send = "EHLO cheddar.bergmans.us\r"; }
          { expect = "^250 "; }
          { send = "QUIT\r"; }
        ];
      };
    };
  };
}
