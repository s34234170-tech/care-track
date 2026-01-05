
## Overview

CareTrack is a blockchain-based smart contract system built on Clarity that manages elder care services, tracking caregivers' duties, work hours, and payments. This decentralized system ensures transparency, accountability, and fair compensation for caregivers while providing families peace of mind.

## Features

### Core Functionality
- **Patient Registration**: Register elderly patients requiring care services
- **Caregiver Management**: Onboard and manage qualified caregivers
- **Duty Assignment**: Assign specific care duties to caregivers for patients
- **Time Tracking**: Record work hours and duty completion
- **Payment Processing**: Automated payment calculation and distribution
- **Performance Tracking**: Monitor caregiver ratings and service history
- **Emergency Contacts**: Maintain emergency contact information
- **Care Reports**: Document daily care activities and observations

## Contract Functions

### Administrative Functions
- `register-patient`: Register a new patient in the system
- `register-caregiver`: Add a new caregiver to the platform
- `update-caregiver-rate`: Modify caregiver hourly payment rate
- `set-emergency-contact`: Update patient emergency contact information

### Care Management Functions
- `assign-duty`: Assign a care duty to a caregiver for a patient
- `complete-duty`: Mark a duty as completed with hours worked
- `submit-care-report`: Submit daily care activity report
- `rate-caregiver`: Rate caregiver performance (1-5 stars)

### Payment Functions
- `process-payment`: Calculate and process payment for completed duties
- `withdraw-earnings`: Allow caregivers to withdraw their earnings

### Query Functions
- `get-patient-info`: Retrieve patient details
- `get-caregiver-info`: Retrieve caregiver details
- `get-duty-details`: Get specific duty information
- `get-caregiver-earnings`: Check caregiver's total earnings
- `get-patient-care-history`: View patient's care history

## Data Structures

### Patient Record
- Patient ID
- Name
- Age
- Medical conditions
- Care requirements
- Emergency contact
- Registration date

### Caregiver Record
- Caregiver ID
- Name
- Qualifications
- Hourly rate
- Total earnings
- Average rating
- Active status

### Duty Record
- Duty ID
- Patient ID
- Caregiver ID
- Duty type
- Scheduled date
- Hours worked
- Status
- Payment amount

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
# Clone or navigate to the project
cd care-track

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Usage Example

1. Register a patient requiring care
2. Register qualified caregivers
3. Assign duties to caregivers
4. Track duty completion and hours
5. Process payments automatically
6. Review care reports and ratings

## Technical Details

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Contract Size**: 200+ lines
- **No External Dependencies**: Self-contained contract

## Security Considerations

- Owner-only administrative functions
- Input validation on all public functions
- Proper error handling with descriptive error codes
- Protected payment withdrawals
- Duty status verification before payment processing

## Future Enhancements

- Multi-signature approval for high-value payments
- Integration with medical record systems
- Automated scheduling system
- Family member access controls
- Medication tracking features

## License

MIT License

## Contact

For questions or support regarding CareTrack, please refer to the project documentation or submit an issue.
