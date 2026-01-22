# EduBridge Smart Contract

A Clarity smart contract built on the Stacks blockchain for tracking educational program grants, student enrollment, and academic outcomes.

## Overview

EduBridge enables educational institutions to manage grant-funded programs, track student enrollments, and record educational outcomes in a transparent and immutable manner on the blockchain.

## Features

- **Program Management**: Create and manage educational programs with grant allocations
- **Student Enrollment**: Track student enrollments with wallet-based identity
- **Outcome Tracking**: Record graduation status and performance scores
- **Access Control**: Multi-level authorization (contract owner and program admins)
- **Capacity Management**: Enforce enrollment limits per program
- **Transparent Records**: All data stored immutably on the Stacks blockchain

## Contract Architecture

### Data Structures

#### Programs
Each program contains:
- Unique program ID
- Program name
- Institution (principal address)
- Grant amount
- Total capacity
- Current enrollment count
- Active status

#### Students
Each student record includes:
- Unique student ID
- Wallet address
- Student name
- Associated program ID
- Enrollment date (block height)
- Graduation status
- Outcome score

### Access Levels

1. **Contract Owner**: Can create programs and modify grant amounts
2. **Program Admins**: Can enroll students, update outcomes, and manage program status
3. **Public**: Can read all program and student data

## Functions

### Read-Only Functions

#### `get-program`
```clarity
(get-program (program-id uint))
```
Retrieves program details by ID.

#### `get-student`
```clarity
(get-student (student-id uint))
```
Retrieves student details by ID.

#### `get-student-by-wallet`
```clarity
(get-student-by-wallet (wallet principal))
```
Retrieves student details by wallet address.

#### `get-program-count`
```clarity
(get-program-count)
```
Returns the total number of programs created.

#### `get-student-count`
```clarity
(get-student-count)
```
Returns the total number of students enrolled.

#### `is-program-admin`
```clarity
(is-program-admin (program-id uint) (admin principal))
```
Checks if an address is authorized as a program admin.

### Public Functions

#### `create-program`
```clarity
(create-program (name (string-ascii 100)) (grant-amount uint) (capacity uint))
```
**Access**: Contract owner only  
Creates a new educational program with specified grant amount and capacity.

**Parameters**:
- `name`: Program name (max 100 characters)
- `grant-amount`: Total grant amount for the program
- `capacity`: Maximum number of students

**Returns**: Program ID

#### `add-program-admin`
```clarity
(add-program-admin (program-id uint) (new-admin principal))
```
**Access**: Contract owner or existing program admin  
Authorizes a new administrator for a program.

#### `enroll-student`
```clarity
(enroll-student (program-id uint) (student-name (string-ascii 100)) (student-wallet principal))
```
**Access**: Program admin only  
Enrolls a new student in a program.

**Requirements**:
- Program must be active
- Student wallet must not be already enrolled
- Program must have available capacity

**Returns**: Student ID

#### `update-student-outcome`
```clarity
(update-student-outcome (student-id uint) (outcome-score uint) (graduated bool))
```
**Access**: Program admin only  
Updates a student's outcome score and graduation status.

#### `toggle-program-status`
```clarity
(toggle-program-status (program-id uint))
```
**Access**: Program admin only  
Toggles a program between active and inactive status.

#### `update-grant-amount`
```clarity
(update-grant-amount (program-id uint) (new-amount uint))
```
**Access**: Contract owner only  
Updates the grant amount for a program.

## Error Codes

- `u100`: Owner only - action requires contract owner
- `u101`: Not found - requested resource doesn't exist
- `u102`: Already exists - duplicate entry attempted
- `u103`: Unauthorized - insufficient permissions
- `u104`: Invalid amount - amount must be greater than zero
- `u105`: Program inactive - program is not currently accepting enrollments

## Usage Examples

### Deploy the Contract
```bash
clarinet contract deploy EduBridge
```

### Create a Program
```clarity
(contract-call? .EduBridge create-program "Computer Science 101" u50000 u30)
```

### Enroll a Student
```clarity
(contract-call? .EduBridge enroll-student u1 "John Doe" 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Update Student Outcome
```clarity
(contract-call? .EduBridge update-student-outcome u1 u85 true)
```

### Query a Program
```clarity
(contract-call? .EduBridge get-program u1)
```

## Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Stacks wallet for deployment

### Testing
```bash
clarinet test
```

### Local Development
```bash
clarinet console
```

## Security Considerations

- **Access Control**: All sensitive functions are protected with role-based permissions
- **Data Validation**: Input validation prevents invalid data entries
- **Immutability**: Once enrolled, student records maintain historical integrity
- **Transparency**: All program and enrollment data is publicly readable

## Use Cases

1. **Grant Distribution**: Track how educational grants are allocated across programs
2. **Student Progress**: Monitor student enrollment and graduation rates
3. **Outcome Reporting**: Provide transparent reporting on educational outcomes
4. **Institutional Accountability**: Create verifiable records of program performance
5. **Credential Verification**: Students can prove enrollment and graduation status

## Roadmap

Future enhancements could include:
- Credential NFT minting for graduates
- Multi-program enrollment support
- Scholarship distribution mechanisms
- Integration with off-chain educational platforms
- Advanced analytics and reporting functions

## License

This smart contract is provided as-is for educational and institutional use.

## Contributing

Contributions are welcome! Please ensure all changes maintain backward compatibility and include appropriate tests.

## Support

For questions or issues, please open an issue in the repository or contact the development team.