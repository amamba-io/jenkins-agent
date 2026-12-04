package main

empty(value) if {
	count(value) == 0
}

no_violations if {
	empty(deny)
}

test_casc_with_valid_image if {
	tests := {
		"apiVersion": "v1",
		"kind": "ConfigMap",
		"metadata": {"name": "jenkins-casc-config"},
		"data": {"jenkins.yaml": "jenkins:\n  clouds:\n    - kubernetes:\n        templates:\n          - name: \"base\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"base\"\n              image: \"ghcr.io/amamba-io/jenkins-agent-base:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21\"\n          - name: \"nodejs\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"nodejs\"\n              image: \"ghcr.io/amamba-io/jenkins-agent-nodejs:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21\"\n"},
	}
	no_violations with input as tests 
}

test_casc_with_invalid_base if {
	tests := {
		"apiVersion": "v1",
		"kind": "ConfigMap",
		"metadata": {"name": "jenkins-casc-config"},
		"data": {"jenkins.yaml": "jenkins:\n  clouds:\n    - kubernetes:\n        templates:\n          - name: \"base\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"base\"\n              image: \"base:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21\"\n          - name: \"nodejs\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"nodejs\"\n              image: \"ghcr.io/amamba-io/jenkins-agent-nodejs:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21\"\n"},
	}
	deny["'base' should not use image: 'base:latest'"] with input as tests
}

test_casc_with_invalid_jnlp if {
	tests := {
		"apiVersion": "v1",
		"kind": "ConfigMap",
		"metadata": {"name": "jenkins-casc-config"},
		"data": {"jenkins.yaml": "jenkins:\n  clouds:\n    - kubernetes:\n        templates:\n          - name: \"base\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"base\"\n              image: \"ghcr.io/amamba-io/jenkins-agent-base:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:jdk21\"\n          - name: \"nodejs\"\n            namespace: \"jenkins\"\n            containers:\n            - name: \"nodejs\"\n              image: \"ghcr.io/amamba-io/jenkins-agent-nodejs:latest\"\n            - name: \"jnlp\"\n              image: \"ghcr.io/amamba-io/inbound-agent:3396.ve02b_5cde31b_2-5-alpine3.24-jdk21\"\n"},
	}
	deny["'jnlp' should not use image: 'ghcr.io/amamba-io/inbound-agent:jdk21'"] with input as tests
}

test_default_deployments_image if {
	tests := {
		"kind": "Deployment",
		"metadata": {"name": "jenkins"},
		"spec": {"template": {"spec": {
			"initContainers": [
				{
					"name": "copy-auth-plugin",
					"image": "ghcr.io/amamba-io/jenkins:latest-2.580.3",
				},
				{
					"name": "copy-default-config",
					"image": "ghcr.io/amamba-io/jenkins:latest-2.580.3",
				},
				{
					"name": "opentelemetry-auto-instrumentation",
					"image": "ghcr.io/open-telemetry/opentelemetry-operator/autoinstrumentation-java:1.17.0",
				},
			],
			"containers": [
				{
					"name": "jenkins",
					"image": "ghcr.io/amamba-io/jenkins:latest-2.580.3",
				},
				{
					"name": "event-proxy",
					"image": "release.daocloud.io/amamba/amamba-event-proxy:v0.42.0",
				},
			],
		}}},
	}
	no_violations with input as tests
}

test_cotainers_missing if {
	tests := {
		"kind": "Deployment",
		"metadata": {"name": "jenkins"},
		"spec": {"template": {"spec": {
			"initContainers": [{
				"name": "copy-default-config",
				"image": "ghcr.io/amamba-io/jenkins:latest-2.580.3",
			}],
			"containers": [{
				"name": "jenkins",
				"image": "ghcr.io/amamba-io/jenkins:latest-2.580.3",
			}],
		}}},
	}
	deny["'copy-auth-plugin' is not enabled"] with input as tests
	deny["'opentelemetry-auto-instrumentation' is not enabled"] with input as tests
	deny["'event-proxy' is not enabled"] with input as tests
}
