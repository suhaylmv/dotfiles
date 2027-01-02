{
  description = "My NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # no nixpkgs.follows so derivations match cache.numtide.com
    llm-agents.url = "github:numtide/llm-agents.nix";

    herdr-app = {
      url = "github:rodeyseijkens/herdr-app-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zen-browser, spicetify-nix, llm-agents, herdr-app, ... }: {
    nixosConfigurations.excalibur = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit zen-browser spicetify-nix llm-agents herdr-app; };
      modules = [
        { nixpkgs.hostPlatform = "x86_64-linux"; }
        ./configuration.nix
        ./hardware-configuration.nix
        ./modules/spicetify.nix
      ];
    };
  };
}
