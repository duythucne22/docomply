import { ProviderManifestSchema, type ProviderManifest } from "@docomply/contracts";

export function defineProviderManifest(manifest: ProviderManifest): ProviderManifest {
  return ProviderManifestSchema.parse(manifest);
}
