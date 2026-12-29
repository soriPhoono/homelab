{
  inputs,
  lib,
  pkgs,
}:
let
  codingAgentSkills = lib.mergeAttrsList (
    lib.mapAttrsToList
      (
        category: names: lib.genAttrs names (name: "${inputs.awesome-ai-agent-skills}/${category}/${name}")
      )
      {
        agent-engineering = [
          "agent-evaluation"
          "agent-observability"
          "human-in-the-loop"
          "mcp-server-building"
          "multi-agent-orchestration"
          "tool-schema-design"
        ];
        agent-security = [
          "agent-red-teaming"
          "prompt-injection-defense"
          "skill-supply-chain-audit"
        ];
        ai-ml-operations = [
          "data-labeling"
          "hyperparameter-tuning"
          "ml-pipeline-creation"
          "model-deployment"
          "model-training"
        ];
        api-and-integration = [
          "api-design"
          "api-integration"
          "graphql-api-design"
          "oauth-2-0-setup"
          "webhook-setup"
        ];
        code-and-development = [
          "code-documentation"
          "code-review"
          "debugging"
          "refactoring"
          "testing"
          "version-control"
        ];
        database = [
          "database-backup"
          "database-migration"
          "database-schema-design"
          "database-seeding"
          "query-optimization"
        ];
        design-and-ui-ux = [
          "accessibility-testing"
          "frontend-design"
          "logo-design"
          "user-flow-mapping"
          "wireframing"
        ];
        devops-and-infrastructure = [
          "ci-cd"
          "cloud-monitoring"
          "docker-compose-setup"
          "infrastructure-as-code"
          "kubernetes-deployment"
        ];
        security = [
          "dependency-scanning"
          "dynamic-application-security-testing"
          "security-audit"
          "static-application-security-testing"
          "threat-modeling"
        ];
      }
  );
in
{
  programs.opencode.skills =
    (import ../../_private/skills.nix { inherit inputs lib pkgs; }) // codingAgentSkills;
}
