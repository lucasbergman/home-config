{ ... }:
{
  users.users.augie = {
    isNormalUser = true;
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBElMz2sQ7FhOYqa1+/V2UPCZF4wrZiDETLHP41ug8OiuGfaa11zlLijBLQ5GrG2Je3EnWHlEgKQ1rSWjBR0f9zzd3Gy6+rejXxTDhU6n7T5tSUYjnVWVPNtU09iQTEhsZQ== augie@home"
    ];
  };
}
