A blockchain-based smart contract system for preserving cultural traditions through festival registration and documentation.

## Overview

The Cultural Festival Registry is a decentralized platform that allows communities to register, document, and preserve their cultural festivals and traditions on the blockchain. This system ensures that cultural heritage is permanently recorded and accessible for future generations.

## Features

### Festival Registration
- Register new cultural festivals with comprehensive details
- Store festival metadata including name, location, dates, and cultural significance
- Track festival organizers and participants
- Maintain historical records of festivals

### Cultural Preservation
- Document traditional practices and rituals
- Store cultural artifacts and descriptions
- Record cultural knowledge and stories
- Preserve intangible cultural heritage

### Community Management
- Register cultural communities and organizations
- Track community participation in festivals
- Enable community-driven content validation
- Support cultural ambassador roles

### Event Management
- Schedule and track festival events
- Record attendance and participation
- Document event outcomes and cultural impact
- Maintain event histories

## Smart Contract Architecture

The system consists of a single main contract `culture-festival-registry.clar` that handles:

- **Festival Registry**: Core festival registration and management
- **Cultural Documentation**: Storage of cultural information and traditions
- **Community Management**: User roles and community organization
- **Event Tracking**: Festival events and participation tracking

## Key Functions

### Festival Management
- `register-festival`: Register a new cultural festival
- `update-festival-info`: Update festival information
- `get-festival-details`: Retrieve festival information
- `list-festivals-by-region`: Get festivals in a specific area

### Cultural Documentation
- `add-cultural-artifact`: Document cultural items and practices
- `update-artifact-info`: Update cultural documentation
- `get-cultural-heritage`: Retrieve cultural information

### Community Functions
- `register-community`: Register cultural communities
- `join-community`: Become a community member
- `assign-cultural-ambassador`: Assign community roles

### Event Management
- `schedule-festival-event`: Create festival events
- `record-attendance`: Track event participation
- `update-event-status`: Manage event lifecycle

## Data Structures

### Festival Record
- Festival ID (unique identifier)
- Name and description
- Cultural significance
- Location and region
- Dates and schedule
- Organizer information
- Community associations

### Cultural Artifact
- Artifact ID
- Name and description
- Cultural context
- Associated festivals
- Documentation links
- Historical significance

### Community Profile
- Community ID
- Name and description
- Geographic region
- Cultural traditions
- Member count
- Associated festivals

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm/yarn
- Basic understanding of Clarity smart contracts

### Installation
```bash
# Clone the project
git clone [repository-url]
cd culture-festival-registry

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Usage Examples

```clarity
;; Register a new festival
(contract-call? .culture-festival-registry register-festival 
  "Diwali Festival 2024"
  "Festival of Lights celebrating Hindu traditions"
  "Mumbai, India"
  "Hindu Cultural Community"
  u1735689600) ;; timestamp

;; Add cultural artifact
(contract-call? .culture-festival-registry add-cultural-artifact
  "Traditional Diya Lamps"
  "Clay oil lamps used during Diwali celebrations"
  "diwali-festival-2024"
  "Symbolizes triumph of light over darkness")
```

## Testing

The project includes comprehensive tests covering:
- Festival registration and management
- Cultural documentation functionality
- Community management features
- Event scheduling and tracking
- Error handling and edge cases

Run tests with:
```bash
clarinet test
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Cultural Impact

This registry system aims to:
- Preserve intangible cultural heritage
- Support cultural diversity and inclusion
- Enable global access to cultural information
- Foster cross-cultural understanding
- Provide permanent, tamper-proof cultural records

## License

This project is open source and available under the MIT License.

## Contact

For questions, suggestions, or collaboration opportunities, please reach out to the development team.

---

*Preserving culture, one festival at a time* 🎉🌍