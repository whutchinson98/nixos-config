{
  flake.modules.homeManager.terminal =
    { config, lib, ... }:
    {
      options.dotfiles.jujutsu.sshSigning.enable = lib.mkEnableOption "SSH commit signing for Jujutsu";

      config.programs.jujutsu = {
        enable = true;
        settings = {
          user = {
            email = "will@thehutchery.com";
            name = "Hutch";
          };
          remotes = {
            origin = {
              auto-track-bookmarks = "glob:whutchinson98/*";
            };
            upstream = {
              auto-track-bookmarks = "main";
            };
          };
        }
        // lib.optionalAttrs config.dotfiles.jujutsu.sshSigning.enable {
          signing = {
            behavior = "own";
            sign-all = true;
            backend = "ssh";
            key = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA035Dm81UQvA21ju8Xj4Np3zpfCIVCOshG1eG2pm2lO0pNg43itl6tp6qdsI6nNo96eexQm70IGjQ9oW53z1QrCsnwl0TDwRvHLItMKtluiVo5cNf6ttZNOHg6pZ/sKA+8BH6ySZWZ0EIvDmYEZTSyW2JxdqiMVZE0qAs/qO1aQ9F478Xao3ckylVrqXR7zEVBvBARShMeBWUOvJP6qRLII/C1byVufQABW7jLJ2/bCaGTbeSfxWiX8d6KotD7V/xpwbcLlZgqp84VDmJXmbg9LM0KdsgRfphVFdyQk9RhGpGQhKgXb4Pheumy1qYTr4dfCjgB6g5pEa85hX+NAMvpEzRKisALdtTpheViIrJn0o6rF5xMbTLwiYex5IYmhbU5FG2hO9M7C65WJ6OQP5/K0DQcyP/RUKtvflT/C+YfygR2dnqwb+w6h5X9LhzBPAdWJnmdEUq5dGb7dVnjr9ZU6c/rECCD1lLE/gjnkSgKM4ZYjeQtwUt3Wd+woeLJTw8bTaPZVNUOD3veBxgXnumLPU6s3SiJJBhNtaIXqsA8XNJ+CniRLpfb2nvN2MIsBIPf5MKDOroKXO3V+Nr+vV08mDiv6DIqbqjsst80ZFIJdn1ura93SmQXf9ePIH4s051LZ5ZcRp321WQYRUchNkbJpC3iakyF12iNZi1qPXeNdZvJnyd5Ht1bwS3pmBH6B8S1xw8sS+fznnRc6NZTzLp3egjurM8JXU/MEjd/xqpmiUWK1qAToanFmEbJOaPSeYZcsPBzduvd6LhK7z8DRCFAhjNsXyVU8Q7g5FTYe6ifBDXn/kRnOFfQELReV/huA4E9tS9AXFL4jBODdF8gWp3fEnw0U4ruBPjWm53zKuWOyQAEHqx3uPm77iOoI1SKGKWoorGVhxNCH0ehw2hcmDKbJ1JJMZgDMxd5iW/ypL/d4aF+2e8vXZMqy0wxxZMeZKqScoUMSJJTIxxRqgvZ2Ag/aTThqw7jmDZiufo9GJO7PfauwcdnohyNDYd3TdACpPsLYoocKcbijQIx9ziuP74UT0eTRl3kRB2cr4tygKbJspf9gmkzNt4K6YhARZ8+UNw7Esk6Eau06A4ul0PfXH8QSLM7jkumxQ4oLspzy+gybUBl9rb133HQ2AGJTrODJI33oderL6K23YA0pSVQ71+ao97G1w/SBXi8QMdbXbv3v40KuZlKxiK6gQk7J/Qhx1TjtE04TVQIJx6OUME94/eeznlq8hjHgExB7/K7si04A4yWHCOiom7EqTjDjg0kOQMp1x8cIe3ksth0rxAAHR/9Xfbk1wBRrhMApGhTY8tr0tWkjNUVPwkXDOMwBGCLXe29QsuCcuQNzDxsE2wgWNegdA4Hwbvk/RQxutnkE6owu5KcDsUDi2jJiAzlO4UCPHnemI0XohlxcEW6U6nU8zv7G5Jvz2g6R8YAUXO6ft6cTm2NUcORHkqaOeg26r2sco2lDVkA1YG6VVWwpKqtk95gb0LbbztBWJy5/CWrq0zl89qS8iX2B9rYKYt7F1xs+5VFlDlqI5Jy5AOwYVh8/NRF13IlHvuVZTuEcGd+FGXbANGkg2nDkchMHjt0XGEU1P6WuW9f6QfesZ7j7Muel+zrMA0+KLf8Ydkx1X1Y9+/u9ett8MhqOMDDE08kOI63RNjIolPaT6WtAPfhRg/yZps8y7034AbQBhqBrUsD4+9XpBLLcb5tnC9k3lHIvhEUV2U3NAsdw529CeQBNppyme3j6ce+cQal36pRCFp3H7W7xBVOTq7VLZI437DUEhFjScA hutch@olympus";
          };
        };
      };
    };
}
