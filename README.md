# Blacksmith Forge Custom Order & Project Tracking

## Overview

The Blacksmith Forge Custom Order & Project Tracking platform is a traditional metalworking management system built on the Stacks blockchain using Clarity smart contracts. This decentralized platform enables blacksmiths, metalworkers, and fabrication shops to manage commission requests, track fabrication progress, coordinate material sourcing, document craftsmanship techniques, and schedule client deliveries with complete transparency and accountability.

## Purpose

Traditional metalworking and blacksmithing require careful project management from initial client consultation through final delivery. This platform provides:

- **Commission Management**: Centralized tracking of custom order requests with specifications and pricing
- **Fabrication Progress Tracking**: Real-time updates on project stages from design to completion
- **Material Sourcing Coordination**: Inventory management and supplier coordination for metals and materials
- **Technique Documentation**: Preservation of traditional and modern metalworking methods
- **Delivery Scheduling**: Client coordination and delivery timeline management
- **Quality Assurance**: Verification and certification of completed work

## Features

### Commission Request Management
- Submit custom order requests with detailed specifications
- Track pricing quotes and client approvals
- Document design requirements and reference images
- Manage revision requests and scope changes
- Maintain client communication history

### Fabrication Progress Tracking
- Multi-stage project workflow (design → material prep → forging → finishing → quality check)
- Real-time status updates at each fabrication stage
- Time tracking for labor and cost estimation
- Photo documentation of work in progress
- Milestone completion verification

### Material Sourcing & Inventory
- Track material requirements for each project
- Coordinate with metal suppliers and vendors
- Inventory management for stock materials
- Cost tracking for materials and supplies
- Supplier reliability ratings

### Technique Documentation
- Record traditional blacksmithing techniques used
- Document heat treatment specifications
- Preserve craft knowledge and methods
- Share technique libraries within the community
- Track tool and equipment usage

### Client Delivery Coordination
- Schedule delivery appointments
- Track shipping and logistics
- Manage final payment and invoicing
- Collect client feedback and testimonials
- Handle warranty and maintenance records

## Technical Architecture

### Smart Contracts

The platform consists of one core smart contract:

- **blacksmith-project-coordinator**: Main contract managing commissions, fabrication tracking, material coordination, technique documentation, and delivery scheduling

### Data Models

Key data structures include:
- **Commission Orders**: Client info, specifications, pricing, status, approval flags
- **Project Stages**: Stage type, start/completion timestamps, notes, quality checks
- **Material Records**: Material type, quantity, supplier, cost, delivery status
- **Technique Documentation**: Technique name, description, tools used, parameters
- **Delivery Records**: Scheduled date, delivery method, tracking info, completion status

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet interaction

### Installation

1. Clone the repository:
```bash
git clone https://github.com/zakariyyam662/Blacksmith-forge-custom-order-project-tracking.git
cd Blacksmith-forge-custom-order-project-tracking
```

2. Install dependencies:
```bash
npm install
```

3. Run Clarinet console:
```bash
clarinet console
```

### Testing

Run the test suite:
```bash
clarinet test
```

Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Submit Commission Request
```clarity
(contract-call? .blacksmith-project-coordinator submit-commission
  client-principal
  "Custom wrought iron gate with Celtic knot design"
  u50000000 ;; price in micro-STX
  u30 ;; estimated days
)
```

### Update Fabrication Progress
```clarity
(contract-call? .blacksmith-project-coordinator update-project-stage
  commission-id
  "forging"
  "Main gate frame completed, starting decorative scrollwork"
)
```

### Record Material Purchase
```clarity
(contract-call? .blacksmith-project-coordinator add-material-record
  commission-id
  "Mild steel flat bar 1/2 x 2 inch"
  u100 ;; quantity in feet
  u25000 ;; cost in cents
  "MetalMart Supply Co"
)
```

## Contract Functions

### Public Functions

- `submit-commission`: Create new custom order request
- `approve-commission`: Client or blacksmith approval of specifications
- `update-project-stage`: Log progress at different fabrication phases
- `add-material-record`: Document material purchases and sourcing
- `record-technique`: Save craftsmanship methods and parameters
- `schedule-delivery`: Set delivery dates and coordinate with client
- `complete-delivery`: Mark project as delivered with confirmation
- `add-project-note`: General notes and updates for commission
- `update-commission-price`: Adjust pricing based on scope changes

### Read-Only Functions

- `get-commission`: Retrieve complete commission details
- `get-project-stages`: View all fabrication stages for a commission
- `get-materials-list`: Access all materials for a project
- `get-technique-details`: View specific technique documentation
- `get-delivery-info`: Retrieve delivery schedule and status
- `get-commission-by-client`: List all commissions for a client
- `get-active-projects`: View all in-progress fabrications
- `calculate-project-costs`: Compute total material and labor costs

## Security Considerations

- Only authorized blacksmiths can create and update commissions
- Clients must approve final pricing before fabrication begins
- Material costs are immutable once recorded for transparency
- Delivery confirmation requires client or blacksmith signature
- Technique documentation is publicly readable but modification restricted
- All price adjustments require mutual agreement

## Project Workflow

1. **Commission Submission**: Client submits request or blacksmith creates commission
2. **Quote & Approval**: Price quote generated and client approves
3. **Material Sourcing**: Materials ordered and received
4. **Design Phase**: Detailed design drawings and specifications
5. **Fabrication**: Multi-stage metalworking process
6. **Quality Check**: Inspection and finishing touches
7. **Delivery**: Coordination and final handoff to client
8. **Follow-up**: Warranty tracking and maintenance records

## Roadmap

- [ ] Integration with metalworking marketplace for commission discovery
- [ ] Photo and video upload support for progress documentation
- [ ] Client portal for real-time project tracking
- [ ] Supplier API integration for automated material ordering
- [ ] Mobile app for field updates from the forge
- [ ] Community technique library with tutorial videos
- [ ] Insurance and certification integration
- [ ] Carbon offset tracking for forge operations

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -m 'Add new feature'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or suggestions:
- Open an issue on GitHub
- Join our community Discord server
- Email: support@blacksmithforge-tracker.io

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarinet development team for smart contract tools
- Traditional blacksmithing community for craft expertise

---

**Forged with 🔥 for the metalworking community**
