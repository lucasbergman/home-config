This directory contains a NixOS configurations, one directory per host:

- cheddar: server on Akamai (formerly Linode)
- hedwig: server in the house
- pinchy: small server on Akamai (formerly Linode), playing with agents
- snowball: desktop in the house
- spot: small server on Akamai (formerly Linode), Nebula lighthouse

## Notes on setting up a new host

Generate and install a key for the GCP service account:

```shell
$ gcloud iam service-accounts keys create NEWHOST-key.json \
    --iam-account=instance-NEWHOST@bergmans-services.iam.gserviceaccount.com
$ scp NEWHOST-key.json NEWHOST.bergmans.us:

# on the new host
$ sudo install -o 0 -g 0 -m 400 NEWHOST-key.json /etc/gcp-instance-creds.json
$ sudo systemctl restart instance-key.service
$ sudo systemctl restart acme-order-renew-NEWHOST.bergmans.us.service
```

Generate, sign, and install a new Nebula key and certificate:

```shell
$ nebula-cert sign -name NEWHOST.priv.bergman.house -ip "10.7.1.NEWADDR/24"
$ scp NEWHOST.priv.bergman.house.{crt,key} NEWHOST.bergmans.us:

# on the new host
$ sudo install -m 440 -o 0 -g nebula-bergnet NEWHOST.priv.bergman.house.key /etc/nebula-bergnet-host.key
$ sudo install -m 444 -o 0 -g nebula-bergnet NEWHOST.priv.bergman.house.crt /etc/nebula-bergnet-host.crt
$ sudo systemctl restart nebula@bergnet.service
```

## SSH Host CA

Host certificates are signed with a P-384 SSH CA key whose private key is stored in GCP
Secret Manager (`ssh-host-ca-key` in `bergmans-services`, provisioned via
`assets/secrets.nix`).

One-time CA setup (after `nix run .#terraform-apply` creates the secret):

```shell
$ tmpdir=$(mktemp -d)
$ ssh-keygen -t ecdsa -b 384 -f "$tmpdir/ssh_host_ca" -C "bergman-ssh-host-ca"
$ gcloud secrets versions add ssh-host-ca-key \
    --project=bergmans-services \
    --data-file="$tmpdir/ssh_host_ca"
$ cp "$tmpdir/ssh_host_ca.pub" nixos/common/global/ssh-host-ca.pub
$ rm -rf "$tmpdir"
```

On non-NixOS clients (macOS, Windows, phone), add one line to `~/.ssh/known_hosts`:

```text
@cert-authority bergman.house,*.bergman.house,*.bergmans.us,10.7.1.* <contents of ssh-host-ca.pub>
```

Sign a host's public keys (repeat after provisioning or rotating host keys) using
[`scripts/ssh-sign-host-keys.sh`](../../scripts/ssh-sign-host-keys.sh):

```shell
$ ./scripts/ssh-sign-host-keys.sh NEWHOST   # or "all"
```

The script fetches `ssh-host-ca-key` from GCP Secret Manager, copies the host's public
keys, signs them with the host's principals, and places the resulting `*-cert.pub` files
in `nixos/hosts/<host>/` (where `nixos/common/global/ssh.nix` automatically wires them
into `sshd`). Stage/commit the new certs and redeploy the host.
