
## Overview

InternX is a decentralized blockchain-based platform that connects verified students with companies offering internship opportunities. The smart contract ensures transparent, verifiable, and secure matching between students seeking internships and companies looking for talent.

## Features

### For Students
- **Profile Registration**: Create verified student profiles with educational credentials
- **Internship Applications**: Apply to available internship positions
- **Skill Management**: Add and showcase relevant skills
- **Application Tracking**: Monitor application status in real-time
- **Reputation System**: Build credibility through completed internships

### For Companies
- **Company Registration**: Register as verified internship providers
- **Internship Posting**: Create and manage internship opportunities
- **Application Management**: Review and process student applications
- **Student Selection**: Accept or reject applications
- **Completion Verification**: Mark internships as completed

### Platform Features
- **Verification System**: Students and companies must be verified before participation
- **Status Tracking**: Real-time tracking of application states (pending, accepted, rejected, completed)
- **On-chain Records**: Immutable record of all internships and completions
- **Security**: Role-based access control and validation checks
- **Transparency**: All interactions recorded on the blockchain

## Contract Functions

### Administrative Functions
- `initialize-contract`: Set up contract owner
- `verify-student`: Verify student accounts
- `verify-company`: Verify company accounts
- `update-platform-fee`: Adjust platform fees

### Student Functions
- `register-student`: Register as a student with profile information
- `update-student-profile`: Update student details
- `add-skill`: Add skills to student profile
- `apply-for-internship`: Submit internship application
- `complete-internship`: Mark internship as completed (by student)

### Company Functions
- `register-company`: Register as a company
- `update-company-profile`: Update company information
- `create-internship`: Post new internship opportunity
- `update-internship`: Modify existing internship details
- `close-internship`: Close internship posting
- `review-application`: Accept or reject student applications
- `verify-completion`: Confirm internship completion

### Read-only Functions
- `get-student-profile`: Retrieve student information
- `get-company-profile`: Retrieve company information
- `get-internship-details`: Get specific internship information
- `get-application-status`: Check application status
- `get-student-applications`: List all student applications
- `get-internship-applications`: List applications for an internship
- `get-active-internships`: List all active internships
- `is-student-verified`: Check student verification status
- `is-company-verified`: Check company verification status

## Data Structures

### Student Profile
- Principal (wallet address)
- Name
- Email hash
- Institution
- Skills list
- Verification status
- Reputation score
- Total completed internships
- Registration timestamp

### Company Profile
- Principal (wallet address)
- Company name
- Industry
- Description
- Verification status
- Total internships posted
- Registration timestamp

### Internship
- Unique ID
- Company principal
- Title
- Description
- Required skills
- Duration (in days)
- Stipend amount
- Status (active/closed)
- Maximum applicants
- Current applicant count
- Creation timestamp

### Application
- Unique ID
- Student principal
- Internship ID
- Cover letter
- Application status (pending/accepted/rejected/completed)
- Application timestamp
- Review timestamp

## Usage Guide

### For Students

1. **Register**: Call `register-student` with your profile details
2. **Get Verified**: Wait for platform admin to verify your account
3. **Add Skills**: Use `add-skill` to showcase your abilities
4. **Browse Internships**: View active internships using `get-active-internships`
5. **Apply**: Submit applications using `apply-for-internship`
6. **Track Status**: Monitor your applications with `get-student-applications`
7. **Complete**: After finishing, mark internship as completed

### For Companies

1. **Register**: Call `register-company` with company details
2. **Get Verified**: Wait for platform verification
3. **Post Internships**: Create opportunities using `create-internship`
4. **Review Applications**: Check applications with `get-internship-applications`
5. **Accept Students**: Use `review-application` to accept/reject
6. **Verify Completion**: Confirm internship completion with `verify-completion`

## Security Features

- **Verification Required**: All participants must be verified
- **Access Control**: Functions restricted to authorized users
- **Data Validation**: Input validation on all functions
- **Status Management**: Proper state transitions for applications
- **Immutable Records**: All completed internships permanently recorded

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Contract Type**: Single contract deployment
- **Data Storage**: On-chain maps and data variables

## Setup and Deployment

1. Install Clarinet CLI
2. Clone this repository
3. Navigate to project directory
4. Run `clarinet check` to verify syntax
5. Run `clarinet test` to execute tests
6. Deploy using `clarinet deploy`

## Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Open Clarinet console
clarinet console
```

## License

MIT License

## Support

For issues, questions, or contributions, please open an issue on the project repository.
