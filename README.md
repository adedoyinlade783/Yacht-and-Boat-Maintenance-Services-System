# Yacht and Boat Maintenance Services System

A comprehensive blockchain-based system for managing yacht and boat maintenance services, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a decentralized platform for yacht and boat owners to manage maintenance schedules, coordinate with service providers, track equipment inspections, and maintain compliance records. The system ensures transparency in pricing, service quality documentation, and facilitates coordination between marinas, service providers, and insurance companies.

## Core Features

### 1. Maintenance Scheduling (`maintenance-scheduler.clar`)
- Schedule regular maintenance tasks
- Track maintenance history and completion status
- Manage recurring maintenance intervals
- Priority-based task management

### 2. Service Provider Management (`service-provider.clar`)
- Register and verify service providers
- Track provider ratings and reviews
- Manage service capabilities and certifications
- Handle service provider availability

### 3. Equipment Inspection System (`equipment-inspector.clar`)
- Schedule and track equipment inspections
- Maintain safety compliance records
- Generate inspection reports
- Track equipment condition over time

### 4. Pricing and Quality Management (`pricing-quality.clar`)
- Transparent pricing for all services
- Service quality ratings and reviews
- Cost tracking and budgeting
- Performance metrics and analytics

### 5. Marina and Insurance Coordination (`marina-insurance.clar`)
- Slip management and coordination
- Insurance documentation and claims
- Survey coordination and records
- Compliance tracking

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

1. **maintenance-scheduler.clar** - Core maintenance scheduling logic
2. **service-provider.clar** - Service provider registration and management
3. **equipment-inspector.clar** - Equipment inspection and safety compliance
4. **pricing-quality.clar** - Pricing transparency and quality tracking
5. **marina-insurance.clar** - Marina coordination and insurance management

## Data Types

### Vessel Information
- Vessel ID (unique identifier)
- Owner principal
- Vessel type, length, year
- Current location and marina

### Maintenance Records
- Task ID and description
- Scheduled and completed dates
- Service provider information
- Cost and quality ratings

### Service Providers
- Provider ID and credentials
- Service capabilities
- Ratings and reviews
- Availability status

### Inspections
- Inspection ID and type
- Equipment details
- Compliance status
- Next inspection due date

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
npm install
clarinet check
clarinet test
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Schedule Maintenance
```clarity
(contract-call? .maintenance-scheduler schedule-maintenance 
  u1 ;; vessel-id
  "Engine Oil Change" ;; task description
  u30 ;; days until due
  u500) ;; estimated cost
