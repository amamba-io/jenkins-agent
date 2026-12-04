package main

deny contains msg if {
	input.kind == "Deployment"
	container := input.spec.template.spec.initContainers[_]
	not is_copy_default_config_image(container)
	not is_copy_auth_plugin_image(container)
	not is_instrumentation_image(container)

	msg := sprintf("%v should not use image: '%v'", [container.name, container.image])
}

is_copy_default_config_image(container) if {
	container.name == "copy-default-config"
	container.image == "ghcr.io/amamba-io/jenkins:latest-2.580.3"
}

is_copy_auth_plugin_image(container) if {
	container.name == "copy-auth-plugin"
	container.image == "ghcr.io/amamba-io/jenkins:latest-2.580.3"
}

is_instrumentation_image(container) if {
	container.name == "opentelemetry-auto-instrumentation"
	container.image == "ghcr.io/open-telemetry/opentelemetry-operator/autoinstrumentation-java:1.17.0"
}

deny contains msg if {
	input.kind == "Deployment"
	container := input.spec.template.spec.containers[_]
	not is_jenkins_image(container)
	not is_event_proxy_image(container)

	msg := sprintf("%v should not use image: '%v'", [container.name, container.image])
}

is_jenkins_image(container) if {
	container.name == "jenkins"
	container.image == "ghcr.io/amamba-io/jenkins:latest-2.580.3"
}

is_event_proxy_image(container) if {
	container.name == "event-proxy"
	container.image == "release.daocloud.io/amamba/amamba-event-proxy:v0.18.0-alpha.0"
}

deny contains msg if {
	input.kind == "Deployment"
	not has_container(input.spec.template.spec.initContainers, "copy-auth-plugin")

	msg := "'copy-auth-plugin' is not enabled"
}

has_container(containers, name) if {
	some i
	containers[i].name == name
}


deny contains msg if {
	input.kind == "ConfigMap"
	input.metadata.name == "jenkins-casc-config"

	data1 := input.data["jenkins.yaml"]
	obj := yaml.unmarshal(data1)
	msg := find_unknown_images(obj.jenkins.clouds[_].kubernetes.templates[_].containers[_])
}

is_jnlp_image(container) if {
	container.name == "jnlp"
	container.image == "ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21"
}

is_agent_image(container) if {
	some name
	agents[name].container == container.name
	agents[name].image ==  container.image
}

find_unknown_images(container) := msg if {
	not is_jnlp_image(container)
	not is_agent_image(container)
	msg := sprintf("'%v' should not use image: '%v'", [container.name, container.image])
}

# Validate storage-conf ConfigMap
deny contains msg if {
	input.kind == "ConfigMap"
	input.metadata.name == "storage-conf"
	not contains_storage_section(input.data["storage.conf"])

	msg := "storage.conf must contain [storage] section"
}

contains_storage_section(content) if {
	regex.match(`\[storage\]`, content)
}

# Validate insecure-registries ConfigMap format
deny contains msg if {
	input.kind == "ConfigMap"
	input.metadata.name == "insecure-registries"
	not has_valid_registry_block(input.data["registries.conf"])

	msg := "registries.conf must contain valid [[registry]] blocks"
}

has_valid_registry_block(content) if {
	regex.match(`\[\[registry\]\].*location`, content)
}
