## Overview

This PR introduces a complete smart contract system for managing browser tab distribution across multiple instances. The implementation includes two independent Clarity contracts that work together conceptually to address tab hoarding and memory management challenges.

## Changes

### Contracts Added

#### 1. guilt-aware-pin-policy.clar (329 lines)

A sophisticated tab management contract that implements guilt-based pinning logic:

**Core Features:**
- Tab registration with guilt score tracking
- Automatic pinning based on configurable thresholds
- Guilt decay mechanism over time (reduces guilt when tabs are accessed)
- User-specific settings and preferences
- Historical guilt score tracking
- Tab limit enforcement (200 tabs per user)

**Key Functions:**
- `register-tab` - Creates new tab entry with initial guilt score
- `update-guilt-score` - Modifies guilt metrics and applies auto-pin rules
- `pin-tab` / `unpin-tab` - Manual tab pinning control
- `access-tab` - Records access and applies guilt decay
- `set-guilt-threshold` - Configure personal guilt thresholds
- `toggle-auto-pin` - Enable/disable automatic pinning

**Data Structures:**
- Tab registry with metadata (URL, title, timestamps, pin status)
- User settings (thresholds, auto-pin preferences, tab counts)
- Guilt history for temporal tracking

#### 2. memory-leak-emulator.clar (400 lines)

Simulates browser memory consumption patterns with leak tracking:

**Core Features:**
- Browser instance creation and management
- Memory allocation per tab
- Memory leak simulation with configurable rates
- Garbage collection simulation (10% reclaim)
- Memory snapshots at block heights
- Leak event logging

**Key Functions:**
- `create-browser-instance` - Initialize new browser profile
- `allocate-memory` - Add tab memory footprint
- `deallocate-memory` - Remove tab and free memory
- `simulate-leak` - Apply time-based memory leak
- `force-garbage-collection` - Trigger memory reclaim
- `set-leak-rate` - Configure leak behavior
- `terminate-instance` - Shutdown browser instance

**Data Structures:**
- Browser instances (name, memory, tab count, leak rate)
- Per-tab memory tracking
- User statistics aggregation
- Historical memory snapshots
- Leak event records

## Technical Details

### Contract Independence
Both contracts operate independently without cross-contract calls or trait implementations, ensuring:
- Gas efficiency
- Simplified testing
- Reduced attack surface
- Clear separation of concerns

### Security Features
- Authorization checks on all state-changing operations
- Input validation (guilt scores 0-100, memory limits)
- Integer overflow protection via Clarity's safe math
- User-scoped data isolation

### Memory Management (memory-leak-emulator)
- Base memory per instance: 50MB
- Max memory per instance: 8GB
- Max instances per user: 10
- Leak rate: 0-1000 basis points
- Leak calculation: `(base_memory * rate / 10000) * blocks_elapsed`

### Guilt System (guilt-aware-pin-policy)
- Guilt scores: 0-100 scale
- Default threshold: 75
- Decay tiers:
  - 1000+ blocks: -5 guilt
  - 500+ blocks: -3 guilt
  - 100+ blocks: -1 guilt

## Testing

All contracts pass `clarinet check` validation with only minor warnings about unchecked string inputs (expected for user-provided data).

```
✔ 2 contracts checked
! 5 warnings detected
```

## Configuration Updates

- `Clarinet.toml` updated with both contract definitions
- Test scaffolding generated for both contracts
- Package configuration maintained

## Future Enhancements

Potential improvements for subsequent iterations:
- Cross-contract queries (guilt score affecting memory simulation)
- Batch operations for efficiency
- Events/logs for off-chain indexing
- Admin functions for global parameter tuning
- Multi-monitor distribution algorithms

## Contract Metrics

| Contract | Lines | Functions | Read-Only | Public | Private |
|----------|-------|-----------|-----------|--------|---------|
| guilt-aware-pin-policy | 329 | 15 | 5 | 10 | 4 |
| memory-leak-emulator | 400 | 18 | 6 | 9 | 3 |

**Total:** 729 lines of Clarity code
