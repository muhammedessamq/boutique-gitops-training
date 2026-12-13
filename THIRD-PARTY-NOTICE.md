# Upstream attribution

The fallback raw manifests and Helm starter are derived from Google LLC's Online Boutique v0.10.3, Apache License 2.0. The full license and original source headers are preserved in [source/upstream](../source/upstream/) (relative to this notice). Source: https://github.com/GoogleCloudPlatform/microservices-demo/tree/v0.10.3.

Changes: select frontend, productcatalogservice, currencyservice, cartservice and Redis; use versioned prebuilt images for preparation; omit frontend-external LoadBalancer; add a classroom ingress; set explicit replicas/namespace; parameterize the four student services' images, replicas and resources for Helm. Original names, selectors, dependencies, probes and security settings are retained. Student imports use their own current manifests instead of overwriting them with this fallback.
