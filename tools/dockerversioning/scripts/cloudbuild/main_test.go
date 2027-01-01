package main

import (
	"reflect"
	"strings"
	"testing"

	"github.com/GoogleCloudPlatform/click-to-deploy/tools/dockerversioning/versions"
	yaml "gopkg.in/yaml.v2"
)

type parsedCloudBuild struct {
	Steps []struct {
		Name    string   `yaml:"name"`
		ID      string   `yaml:"id"`
		Args    []string `yaml:"args"`
		WaitFor []string `yaml:"waitFor"`
	} `yaml:"steps"`
	Timeout string `yaml:"timeout"`
	Options struct {
		MachineType           string `yaml:"machineType"`
		RequestedVerifyOption string `yaml:"requestedVerifyOption"`
	} `yaml:"options"`
	Images    []string `yaml:"images"`
	Artifacts struct {
		Oci []struct {
			File         string   `yaml:"file"`
			RegistryPath string   `yaml:"registry_path"`
			Tags         []string `yaml:"tags"`
		} `yaml:"oci"`
	} `yaml:"artifacts"`
}

func testSpec() versions.Spec {
	return versions.Spec{
		Versions: []versions.Version{
			{
				Dir:  "6/debian12/6.1",
				Repo: "activemq6",
				Tags: []string{"6.1.6-debian12", "6.1-debian12", "6.1"},
				Annotations: []versions.Annotation{
					{
						Key:             "com.googleapis.cloudmarketplace.product.service.name",
						AnnotationValue: "services/example.cloudpartnerservices.goog",
					},
				},
				Allowlist: []string{"marketplace.gcr.io"},
			},
			{
				Dir:  "6/debian12/6.2",
				Repo: "activemq6",
				Tags: []string{"6.2.0-debian12", "6.2", "latest"},
				Annotations: []versions.Annotation{
					{
						Key:             "com.googleapis.cloudmarketplace.product.service.name",
						AnnotationValue: "services/example.cloudpartnerservices.goog",
					},
				},
				Allowlist: []string{"marketplace.gcr.io", "docker.io"},
			},
		},
	}
}

func TestRenderCloudBuildConfig_EnableProvenanceOCI(t *testing.T) {
	opts := cloudBuildOptions{
		TimeoutSeconds:   7200,
		DockerImage:      "gcr.io/cloud-builders/docker@sha256:1234",
		EnableProvenance: true,
	}

	rendered := renderCloudBuildConfig("gcr.io/$PROJECT_ID", testSpec(), opts)

	var cfg parsedCloudBuild
	if err := yaml.Unmarshal([]byte(rendered), &cfg); err != nil {
		t.Fatalf("rendered YAML failed to parse: %v\n%s", err, rendered)
	}

	if cfg.Options.RequestedVerifyOption != "VERIFIED" {
		t.Errorf("requestedVerifyOption = %q, want VERIFIED", cfg.Options.RequestedVerifyOption)
	}
	if len(cfg.Images) != 0 {
		t.Errorf("images should be omitted when enable_provenance is true, got %v", cfg.Images)
	}

	if len(cfg.Artifacts.Oci) != 2 {
		t.Fatalf("got %d artifacts.oci entries, want 2:\n%s", len(cfg.Artifacts.Oci), rendered)
	}

	wantOci := []struct {
		file         string
		registryPath string
		tags         []string
	}{
		{
			file:         "/workspace/oci-image-0.tar",
			registryPath: "gcr.io/$PROJECT_ID/activemq6:6.1.6-debian12",
			tags:         []string{"6.1-debian12", "6.1"},
		},
		{
			file:         "/workspace/oci-image-1.tar",
			registryPath: "gcr.io/$PROJECT_ID/activemq6:6.2.0-debian12",
			tags:         []string{"6.2", "latest"},
		},
	}

	for i, want := range wantOci {
		got := cfg.Artifacts.Oci[i]
		if got.File != want.file {
			t.Errorf("oci[%d].file = %q, want %q", i, got.File, want.file)
		}
		if got.RegistryPath != want.registryPath {
			t.Errorf("oci[%d].registry_path = %q, want %q", i, got.RegistryPath, want.registryPath)
		}
		if !reflect.DeepEqual(got.Tags, want.tags) {
			t.Errorf("oci[%d].tags = %v, want %v", i, got.Tags, want.tags)
		}
	}

	var ociBuildSteps int
	for _, step := range cfg.Steps {
		if !strings.HasPrefix(step.ID, "build-and-push-image-") {
			continue
		}
		ociBuildSteps++
		argsJoined := strings.Join(step.Args, " ")
		if strings.Contains(argsJoined, "--push") {
			t.Errorf("step %s must not pass --push when enable_provenance is true: %v", step.ID, step.Args)
		}
		if !strings.Contains(argsJoined, "--provenance=false") {
			t.Errorf("step %s missing --provenance=false: %v", step.ID, step.Args)
		}
		if !strings.Contains(argsJoined, "--output=type=oci,dest=/workspace/oci-image-") {
			t.Errorf("step %s missing OCI tar output flag: %v", step.ID, step.Args)
		}
		if strings.Contains(argsJoined, "--annotation=index,") {
			t.Errorf("step %s must not pass index annotations on single-platform OCI export: %v", step.ID, step.Args)
		}
		if !strings.Contains(argsJoined, "--annotation=manifest:com.googleapis.cloudmarketplace.product.service.name=services/example.cloudpartnerservices.goog") {
			t.Errorf("step %s missing preserved manifest annotation: %v", step.ID, step.Args)
		}
		if len(step.WaitFor) == 0 {
			t.Errorf("step %s should have non-empty waitFor", step.ID)
		}
	}
	if ociBuildSteps != 2 {
		t.Errorf("got %d build-and-push-image steps, want 2", ociBuildSteps)
	}
}

func TestRenderCloudBuildConfig_EnableProvenanceSingleTagAndBuilderExcluded(t *testing.T) {
	spec := versions.Spec{
		Versions: []versions.Version{
			{
				Dir:     "builder",
				Repo:    "builder",
				Tags:    []string{"v1"},
				Builder: true,
			},
			{
				Dir:       "app",
				Repo:      "app",
				Tags:      []string{"1.0.0"},
				Allowlist: []string{"marketplace.gcr.io"},
			},
		},
	}

	rendered := renderCloudBuildConfig("gcr.io/$PROJECT_ID", spec, cloudBuildOptions{
		EnableProvenance: true,
	})

	var cfg parsedCloudBuild
	if err := yaml.Unmarshal([]byte(rendered), &cfg); err != nil {
		t.Fatalf("rendered YAML failed to parse: %v\n%s", err, rendered)
	}

	if len(cfg.Artifacts.Oci) != 1 {
		t.Fatalf("got %d artifacts.oci entries (builder should be excluded), want 1:\n%s", len(cfg.Artifacts.Oci), rendered)
	}
	if cfg.Artifacts.Oci[0].File != "/workspace/oci-image-1.tar" {
		t.Errorf("oci[0].file = %q, want /workspace/oci-image-1.tar", cfg.Artifacts.Oci[0].File)
	}
	if cfg.Artifacts.Oci[0].RegistryPath != "gcr.io/$PROJECT_ID/app:1.0.0" {
		t.Errorf("oci[0].registry_path = %q, want gcr.io/$PROJECT_ID/app:1.0.0", cfg.Artifacts.Oci[0].RegistryPath)
	}
	if len(cfg.Artifacts.Oci[0].Tags) != 0 {
		t.Errorf("oci[0].tags = %v, want empty for single-tag image", cfg.Artifacts.Oci[0].Tags)
	}
}

func TestRenderCloudBuildConfig_ProvenanceDisabledPreservesLegacyPush(t *testing.T) {
	rendered := renderCloudBuildConfig("gcr.io/$PROJECT_ID", testSpec(), cloudBuildOptions{
		EnableProvenance: false,
	})

	var cfg parsedCloudBuild
	if err := yaml.Unmarshal([]byte(rendered), &cfg); err != nil {
		t.Fatalf("rendered YAML failed to parse: %v\n%s", err, rendered)
	}

	if cfg.Options.RequestedVerifyOption != "NOT_VERIFIED" {
		t.Errorf("requestedVerifyOption = %q, want NOT_VERIFIED", cfg.Options.RequestedVerifyOption)
	}
	if len(cfg.Artifacts.Oci) != 0 {
		t.Errorf("artifacts.oci should be empty when enable_provenance is false, got %v", cfg.Artifacts.Oci)
	}
	if !strings.Contains(rendered, "'--push'") {
		t.Errorf("legacy push build should preserve --push:\n%s", rendered)
	}
	if !strings.Contains(rendered, "'--annotation=index,manifest:com.googleapis.cloudmarketplace.product.service.name=services/example.cloudpartnerservices.goog'") {
		t.Errorf("legacy push build should preserve index,manifest annotation:\n%s", rendered)
	}
	if strings.Contains(rendered, "Run_secure_content_scan") || strings.Contains(rendered, "louhi-helper") {
		t.Errorf("secure content scan should be omitted by default:\n%s", rendered)
	}
}

func TestRenderCloudBuildConfig_ContentScanDisabledByDefaultWithProvenance(t *testing.T) {
	rendered := renderCloudBuildConfig("gcr.io/$PROJECT_ID", testSpec(), cloudBuildOptions{
		EnableProvenance: true,
	})

	var cfg parsedCloudBuild
	if err := yaml.Unmarshal([]byte(rendered), &cfg); err != nil {
		t.Fatalf("rendered YAML failed to parse: %v\n%s", err, rendered)
	}

	for _, step := range cfg.Steps {
		if strings.HasPrefix(step.ID, "Run_secure_content_scan-") || strings.Contains(step.Name, "louhi-helper") {
			t.Errorf("unexpected secure content scan step when enable_content_scan is false: %+v", step)
		}
	}
}

func TestRenderCloudBuildConfig_EnableContentScanRequiresAllowlist(t *testing.T) {
	spec := versions.Spec{
		Versions: []versions.Version{
			{
				Dir:       "with-allowlist",
				Repo:      "app",
				Tags:      []string{"1.0.0"},
				Allowlist: []string{"marketplace.gcr.io", "docker.io"},
			},
			{
				Dir:  "without-allowlist",
				Repo: "app",
				Tags: []string{"2.0.0"},
			},
		},
	}

	rendered := renderCloudBuildConfig("gcr.io/$PROJECT_ID", spec, cloudBuildOptions{
		EnableContentScan: true,
	})

	var cfg parsedCloudBuild
	if err := yaml.Unmarshal([]byte(rendered), &cfg); err != nil {
		t.Fatalf("rendered YAML failed to parse: %v\n%s", err, rendered)
	}

	var scanSteps int
	for _, step := range cfg.Steps {
		if !strings.HasPrefix(step.ID, "Run_secure_content_scan-") {
			continue
		}
		scanSteps++
		wantID := "Run_secure_content_scan-gcr.io/$PROJECT_ID/app:1.0.0"
		if step.ID != wantID {
			t.Errorf("scan step id = %q, want %q", step.ID, wantID)
		}
		wantArgs := []string{"secure_content_scan", "--allowed_prefixes", "marketplace.gcr.io", "docker.io"}
		if !reflect.DeepEqual(step.Args, wantArgs) {
			t.Errorf("scan step args = %v, want %v", step.Args, wantArgs)
		}
		wantWaitFor := []string{"build-and-push-image-gcr.io/$PROJECT_ID/app:1.0.0"}
		if !reflect.DeepEqual(step.WaitFor, wantWaitFor) {
			t.Errorf("scan step waitFor = %v, want %v", step.WaitFor, wantWaitFor)
		}
	}
	if scanSteps != 1 {
		t.Errorf("got %d secure content scan steps, want 1 (only version with non-empty allowlist):\n%s", scanSteps, rendered)
	}
}
