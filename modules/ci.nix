{
  inputs,
  lib,
  self,
  ...
}:
{
  imports = [
    inputs.github-actions.flakeModule
  ];

  perSystem = { config, pkgs, ... }: {
    checks =
      lib.mapAttrs' (name: host: lib.nameValuePair "host-${name}" host.config.system.build.toplevel) (
        lib.filterAttrs (name: _: name != "installer") self.nixosConfigurations
      )
      // {
        workflows-fresh = pkgs.runCommand "workflows-fresh" { } ''
          diff -r ${config.githubActions.workflowsDir} ${self + "/.github/workflows"}
          touch $out
        '';
      };

    githubActions = {
      enable = true;
      workflows.ci = {
        name = "CI";
        on = {
          push.branches = [ "main" ];
          pullRequest = { };
        };

        jobs.tests = {
          uses = "nixbuild/nixbuild-action/.github/workflows/ci-workflow.yml@v27";
          secrets = {
            nixbuild_token = "\${{ secrets.NIXBUILD_TOKEN }}";
          };
        };
      };
    };

    apps.generate-workflows = {
      type = "app";
      meta.description = "Generate and replace the github workflow files in .github/workflows";
      program = pkgs.writeShellApplication {
        name = "generate-workflows";
        text = ''
          rm -rf .github/workflows
          mkdir -p .github/workflows
          cp -r ${config.githubActions.workflowsDir}/* .github/workflows/
          chmod -R +w .github/workflows
        '';
      };
    };
  };
}
