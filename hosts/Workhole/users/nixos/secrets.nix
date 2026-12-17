{
  lib,
  self,
  pkgs,
  inputs,
  ...
}: let
  hostSecrets = "/persistent/nixos/secrets";
in {
  imports = [
    inputs.nix-secrets.nixosModules.default
  ];
  security.nix-secrets = {
    enable = true;
    extraPackages = with pkgs; [age];
    storage = inputs.secrets; # Relative path to your `secrets` (copied to /nix/store)
    storagePath = hostSecrets; # Absolute path to your `secrets` (copied to /nix/store)
    identityPaths = [
      "${hostSecrets}/keys/identities.txt" # Path to your age private key
    ];
    recipientAliases = {
      nixos = "age1pq137rsm59jg6e52fpg5qjzwznqhc9r9vgzpztqj2gtrwc84f5elknfrkwhv4ks8ncze9f6e66v26u2xn49pf7dx85clys2p5w2fke5hreyr0mzcmew3v2exhydg432sqv6emt4z2eee3rwf6qv5hfj5aaqy9ck9grvxvzr5y256t49c5m6zmnmgmlscemqjtrzyz4hf462t6t02s4edje6c94v7vyqwpfx5ket8tsxj49pz4mnlwqph57nkgzl5qx5pqh7hxwv3kyy6fgj9mlr0vwdnw3hczfsw7pkzwuq90weyh929q8q8guq2p4mnhhpywyuvu454yq9l53dhwkq4r3td7mqvjwjfpn4ng6t0stnx52h2netzpes77245unxgrxv90lh2cshqnpucx8snvppaeg6grztwfwy0r3nvz63twqsel99pww88975dfcykvhp4f2lgwnckrpcjqqq604rqem4ezce2pwv7rtv06av5fvjx3ch6d7fule62vkm39hct0g4ls45yvk9caphvpztf3hxy448v2v6qyzxpf9qvj0pel3zs9jqkyf653n4llm536g8hw0w0z6uv2xau4alwg3q9dl90jfnnr9ylzl0jsalumt4qwt6fl6wzf4n23ay2kfsh2n6mayg9d2lpp3r68regxqjxvzvd3e5qvuz4ggwaxqtupu2cvperfajxgdsfz5g4nxa8wav0wt6gm5ngz9r0rdgp3g4h7cm3wkf6vmjqy25yt430qvkakcu4ndgy2e2x0g7zyfej9g0dpu33vxr5vd5skwc4yueks6nwfw98ayrtat53y49xvfj0ghs9er34sejjk2zn8x6q0v7qdmld4c6wcc68nrcqr5gw5ypy2mvxpt8fs7f0cym834c5ns6ck66v4vaf04qd34z38dlvtzyx3wdrpeu8r9hrrmnnz872pxdndq32ffun6ky8c6ce9c32chdupmh9y44dsfv4n3k3a3evr5hqpqngza88a4nxqhzv854gr2ct3yqgfn7cxmzscfy8ttvvhxkl3dxrxn7tn46ntsc8wdkkemksg3xfjft5hwv2v38nhgyclqs694eveyujwr6gr2ferrs3s8yg3yce33mgeptgc5u3uct0n4x9v74jvqr27mjj7hcs7auwh8wed4ydxp3d3g5t6kvjw40qfnuv4dwvyqz8cff0a9fx6dc8898aywayz2n82qkmuqu8ysw0nqvagpxka7xmacv9r9c52p4ftczudvyjst0us5e63kuky7r23ewzutgk54fss59p292zkzfr0ejzda4dekwudzeeuyqjcax247lddd3mlp6sasz9s78wztnrnkz5dll25th7pg2y35ut535zcpx63wv46u0qjnya4zhqpg4r990x3uswc3raurp9je4r22ykkl5j5q2cpz7p644sp9t5cgz5v2rxchrr6g9rmypaz3jcjghj4zd53hrpya4e72py5xk4ch2drv659r55wuu7tymj6gjkvftgu0a9d89s45aerrzhxackdq62emj42vh3szalnsmjqq8wj8xjl8zqgqcyjcfscrcwhqte2qzc94zh9tr6wgzcfe8p8jfcluszulyn2009sjajz327mqvkh2ajpt7avph9j5aj6jef8cxw47tpz0rwufyq696aq64unjtpwh4wz3059a8c2yjk62xpckxt8x58t4n3pkxm6n4xhc6w8mmsxkx3gu4tjam3knr40mqvmk5pefzqckukw7p7juusggn68g9gwqct83puds85eeu90pjrjce9sc7zrxq8s8kp7upptrjfc764t7zz5yasvk2uvdwj46le9fpdj5xy38crjxc4k75tw5vwvyduzcamx86wvaeyf6d45z8d39qc0q63hky8cs373270rnjg95cnma5xh6hjpqxwhq38y0lk60p";
    };
    # Add your secrets here...
    secrets = {
      "nixos/password" = {
        recipients = ["nixos"];
        neededForUsers = true;
      };
    };
  };

  programs.gnupg.agent = {
    # started in user sessions.
    enable = true;
    enableSSHSupport = true;
    settings = {
      default-cache-ttl = 28800;
      max-cache-ttl = 28800;
      default-cache-ttl-ssh = 28800;
      max-cache-ttl-ssh = 28800;
    };
  };
}
