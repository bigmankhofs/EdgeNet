
;; title: EdgeNet
;; version: 1.0.0
;; summary: Edge infrastructure synthetic tracking for distributed computing, 5G rollout, and low-latency network buildout
;; description: A smart contract for managing and tracking edge computing nodes, 5G infrastructure, and network performance metrics

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-latency (err u105))

;; Node status constants
(define-constant status-active u1)
(define-constant status-inactive u2)
(define-constant status-maintenance u3)
(define-constant status-degraded u4)

;; data vars
;;
(define-data-var total-nodes uint u0)
(define-data-var total-fiveg-sites uint u0)
(define-data-var network-version uint u1)

;; data maps
;;

;; Edge computing nodes registry
(define-map edge-nodes
    { node-id: uint }
    {
        operator: principal,
        location: (string-ascii 100),
        compute-capacity: uint,
        status: uint,
        latency-ms: uint,
        bandwidth-mbps: uint,
        registered-at: uint,
        last-updated: uint
    }
)

;; 5G infrastructure sites
(define-map fiveg-sites
    { site-id: uint }
    {
        operator: principal,
        location: (string-ascii 100),
        coverage-radius-km: uint,
        frequency-band: (string-ascii 20),
        status: uint,
        deployment-date: uint,
        last-updated: uint
    }
)

;; Network performance metrics
(define-map network-metrics
    { metric-id: uint }
    {
        node-id: uint,
        timestamp: uint,
        latency-ms: uint,
        throughput-mbps: uint,
        packet-loss-percent: uint,
        uptime-percent: uint
    }
)

;; Operator permissions
(define-map authorized-operators
    { operator: principal }
    { authorized: bool }
)

;; Node ownership tracking
(define-map node-operators
    { operator: principal, node-id: uint }
    { owns: bool }
)

;; Site ownership tracking
(define-map site-operators
    { operator: principal, site-id: uint }
    { owns: bool }
)

;; public functions
;;

;; Register a new edge computing node
(define-public (register-edge-node (location (string-ascii 100)) (compute-capacity uint) (latency-ms uint) (bandwidth-mbps uint))
    (let
        (
            (node-id (+ (var-get total-nodes) u1))
        )
        (asserts! (is-authorized-operator tx-sender) err-unauthorized)
        (asserts! (<= latency-ms u100) err-invalid-latency)
        (map-set edge-nodes
            { node-id: node-id }
            {
                operator: tx-sender,
                location: location,
                compute-capacity: compute-capacity,
                status: status-active,
                latency-ms: latency-ms,
                bandwidth-mbps: bandwidth-mbps,
                registered-at: block-height,
                last-updated: block-height
            }
        )
        (map-set node-operators
            { operator: tx-sender, node-id: node-id }
            { owns: true }
        )
        (var-set total-nodes node-id)
        (ok node-id)
    )
)

;; Register a new 5G infrastructure site
(define-public (register-fiveg-site (location (string-ascii 100)) (coverage-radius-km uint) (frequency-band (string-ascii 20)))
    (let
        (
            (site-id (+ (var-get total-fiveg-sites) u1))
        )
        (asserts! (is-authorized-operator tx-sender) err-unauthorized)
        (map-set fiveg-sites
            { site-id: site-id }
            {
                operator: tx-sender,
                location: location,
                coverage-radius-km: coverage-radius-km,
                frequency-band: frequency-band,
                status: status-active,
                deployment-date: block-height,
                last-updated: block-height
            }
        )
        (map-set site-operators
            { operator: tx-sender, site-id: site-id }
            { owns: true }
        )
        (var-set total-fiveg-sites site-id)
        (ok site-id)
    )
)

;; Update edge node status
(define-public (update-node-status (node-id uint) (new-status uint))
    (let
        (
            (node (unwrap! (map-get? edge-nodes { node-id: node-id }) err-not-found))
        )
        (asserts! (is-node-operator tx-sender node-id) err-unauthorized)
        (asserts! (is-valid-status new-status) err-invalid-status)
        (map-set edge-nodes
            { node-id: node-id }
            (merge node { status: new-status, last-updated: block-height })
        )
        (ok true)
    )
)

;; Update 5G site status
(define-public (update-fiveg-status (site-id uint) (new-status uint))
    (let
        (
            (site (unwrap! (map-get? fiveg-sites { site-id: site-id }) err-not-found))
        )
        (asserts! (is-site-operator tx-sender site-id) err-unauthorized)
        (asserts! (is-valid-status new-status) err-invalid-status)
        (map-set fiveg-sites
            { site-id: site-id }
            (merge site { status: new-status, last-updated: block-height })
        )
        (ok true)
    )
)

;; Record network performance metrics
(define-public (record-metrics (node-id uint) (metric-id uint) (latency-ms uint) (throughput-mbps uint) (packet-loss-percent uint) (uptime-percent uint))
    (begin
        (asserts! (is-node-operator tx-sender node-id) err-unauthorized)
        (asserts! (<= packet-loss-percent u100) err-invalid-status)
        (asserts! (<= uptime-percent u100) err-invalid-status)
        (map-set network-metrics
            { metric-id: metric-id }
            {
                node-id: node-id,
                timestamp: block-height,
                latency-ms: latency-ms,
                throughput-mbps: throughput-mbps,
                packet-loss-percent: packet-loss-percent,
                uptime-percent: uptime-percent
            }
        )
        (ok true)
    )
)

;; Update node performance characteristics
(define-public (update-node-performance (node-id uint) (latency-ms uint) (bandwidth-mbps uint))
    (let
        (
            (node (unwrap! (map-get? edge-nodes { node-id: node-id }) err-not-found))
        )
        (asserts! (is-node-operator tx-sender node-id) err-unauthorized)
        (asserts! (<= latency-ms u100) err-invalid-latency)
        (map-set edge-nodes
            { node-id: node-id }
            (merge node {
                latency-ms: latency-ms,
                bandwidth-mbps: bandwidth-mbps,
                last-updated: block-height
            })
        )
        (ok true)
    )
)

;; Authorize a new operator (owner only)
(define-public (authorize-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators
            { operator: operator }
            { authorized: true }
        )
        (ok true)
    )
)

;; Revoke operator authorization (owner only)
(define-public (revoke-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators
            { operator: operator }
            { authorized: false }
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get edge node details
(define-read-only (get-edge-node (node-id uint))
    (map-get? edge-nodes { node-id: node-id })
)

;; Get 5G site details
(define-read-only (get-fiveg-site (site-id uint))
    (map-get? fiveg-sites { site-id: site-id })
)

;; Get network metrics
(define-read-only (get-network-metrics (metric-id uint))
    (map-get? network-metrics { metric-id: metric-id })
)

;; Get total number of nodes
(define-read-only (get-total-nodes)
    (ok (var-get total-nodes))
)

;; Get total number of 5G sites
(define-read-only (get-total-fiveg-sites)
    (ok (var-get total-fiveg-sites))
)

;; Get network version
(define-read-only (get-network-version)
    (ok (var-get network-version))
)

;; Check if operator is authorized
(define-read-only (is-authorized-operator (operator principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Check if principal is node operator
(define-read-only (is-node-operator (operator principal) (node-id uint))
    (default-to false (get owns (map-get? node-operators { operator: operator, node-id: node-id })))
)

;; Check if principal is site operator
(define-read-only (is-site-operator (operator principal) (site-id uint))
    (default-to false (get owns (map-get? site-operators { operator: operator, site-id: site-id })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Validate status code
(define-private (is-valid-status (status uint))
    (or
        (is-eq status status-active)
        (or
            (is-eq status status-inactive)
            (or
                (is-eq status status-maintenance)
                (is-eq status status-degraded)
            )
        )
    )
)
