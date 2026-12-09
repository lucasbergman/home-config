{ ... }: {
  users.users.hermes = {
    isNormalUser = true;
    description = "Hermes Agent user";
    group = "hermes";
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBD+z+wtXMvVQBpoOixmZm+srIxDohzSi7O/88uQM5o4qwgoth83sXa/x1dKhQXv5I4h0XaiNXiatawJQbppzcUf3cEb+4ZPj9gzvKxSkIgSq1qWkWuDJdm0qD9Bn6LqtGQ=="
    ];
  };

  users.groups.hermes = { };
}
