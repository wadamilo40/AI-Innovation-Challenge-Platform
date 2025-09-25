# 🤖 AI Innovation Challenge Platform

[![Clarinet](https://img.shields.io/badge/Clarinet-v3-blue)](https://github.com/hirosystems/clarinet)
[![Stacks](https://img.shields.io/badge/Stacks-2.5-orange)](https://www.stacks.co/)
[![Smart Contract](https://img.shields.io/badge/Smart%20Contract-380%20lines-green)](#)

## 🚀 Overview

A decentralized platform built on Stacks blockchain that enables AI innovation challenges with prize pools, community voting, and expert judging. Developers can create AI challenges, submit solutions, and compete for rewards while building their reputation in the AI community.

## ✨ Key Features

### 🏆 Challenge Creation
- Create AI innovation challenges with customizable prize pools
- Set deadlines and categories for focused competition
- Option to mark challenges as AI-assisted or traditional
- Automatic escrow of prize funds

### 💡 Solution Submission
- Submit solutions with detailed descriptions
- Include GitHub repositories and demo links
- Track submission timestamps and status
- Build participant profiles and reputation

### 👨‍⚖️ Expert Judging System
- Assign qualified judges to evaluate solutions
- AI scoring integration for objective assessment
- Winner selection with automated prize distribution
- Transparent judging process

### 🗳️ Community Voting
- Weighted voting system (1-10 points)
- Community engagement and feedback
- Vote tracking and aggregation
- Prevent duplicate voting

### 📊 Reputation & Profiles
- Track solutions submitted and challenges won
- Build AI expertise credentials
- Accumulate earnings and reputation scores
- Transparent performance metrics

## 🏗️ Smart Contract Architecture

### Core Components
- **Challenges**: Prize-backed AI innovation contests
- **Solutions**: Participant submissions with links and descriptions
- **Judges**: Expert evaluators assigned to challenges
- **Votes**: Community scoring system
- **Profiles**: Participant reputation and statistics

### Status Management
- **Challenge Status**: Active → Judging → Completed/Cancelled
- **Solution Status**: Submitted → Winner/Rejected
- **Judge Status**: Active/Inactive assignment tracking

## 🚀 Quick Start

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet) v3.0+
- Stacks wallet
- STX tokens for prize pools

### Installation
```bash
git clone https://github.com/yourusername/AI-Innovation-Challenge-Platform.git
cd AI-Innovation-Challenge-Platform
clarinet check
clarinet test
```

## 💻 Usage Examples

### Create a Challenge
```clarity
(contract-call? .AI-Innovation-Challenge-Platform create-challenge
  "AI Image Recognition Challenge"
  "Build an AI model that can classify images with 95%+ accuracy"
  "computer-vision"
  u50000    ;; 50,000 microSTX prize
  u1440     ;; 1440 blocks (~10 days)
  true      ;; AI-assisted challenge
)
```

### Submit a Solution
```clarity
(contract-call? .AI-Innovation-Challenge-Platform submit-solution
  u1                                    ;; challenge-id
  "Advanced CNN Model"                  ;; title
  "Deep learning model using ResNet architecture with data augmentation"
  "https://github.com/user/ai-solution" ;; github-link
  "https://demo.aimodel.com"            ;; demo-link
)
```

### Vote on Solutions
```clarity
(contract-call? .AI-Innovation-Challenge-Platform vote-solution
  u1        ;; solution-id
  u8        ;; vote weight (1-10)
)
```

### Assign Judge
```clarity
(contract-call? .AI-Innovation-Challenge-Platform assign-judge
  u1                    ;; challenge-id
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; judge principal
)
```

### Judge Solution
```clarity
(contract-call? .AI-Innovation-Challenge-Platform judge-solution
  u1        ;; solution-id
  u92       ;; ai-score (0-100)
  true      ;; is-winner
)
```

## 📚 API Reference

### Public Functions

#### Challenge Management
- `create-challenge(title, description, category, prize-pool, duration-blocks, ai-assisted)` - Create new challenge
- `close-challenge(challenge-id)` - Move challenge to judging phase
- `assign-judge(challenge-id, judge)` - Assign expert judge

#### Solution System
- `submit-solution(challenge-id, title, description, github-link, demo-link)` - Submit solution
- `vote-solution(solution-id, weight)` - Vote on solution (1-10)
- `judge-solution(solution-id, ai-score, is-winner)` - Expert evaluation

#### Profile Management
- `update-ai-expertise(participant, has-expertise)` - Update AI expertise status

#### Platform Administration
- `set-platform-fee(new-fee)` - Update platform fee (max 20%)
- `set-min-prize(new-min)` - Set minimum prize requirement

### Read-Only Functions
- `get-challenge(challenge-id)` - Retrieve challenge details
- `get-solution(solution-id)` - Get solution information
- `get-participant-profile(participant)` - View participant stats
- `get-solution-vote(solution-id, voter)` - Check voting status
- `get-judge-info(challenge-id, judge)` - Judge assignment details
- `get-platform-stats()` - Platform-wide statistics

### Error Codes
- `u400` - Invalid input parameters
- `u401` - Unauthorized access
- `u402` - Insufficient funds
- `u403` - Challenge closed
- `u404` - Challenge not found
- `u405` - Solution not found
- `u406` - Already submitted/assigned
- `u407` - Deadline passed
- `u408` - Invalid status
- `u409` - Not authorized judge

## 🎯 Platform Economics

### Prize Distribution
- **Winner**: ~95% of prize pool (minus platform fee)
- **Platform Fee**: 5% (configurable up to 20%)
- **Minimum Prize**: 1,000 microSTX

### Reputation System
- **+1** per solution submitted
- **+1** per challenge won
- **+50** reputation bonus for winning
- AI expertise certification available

## 🔒 Security Features

### Access Control
- Only challenge creators can assign judges
- Only assigned judges can evaluate solutions
- Platform owner controls fee settings
- Participants control their own profiles

### Fund Safety
- Prize pools locked in contract escrow
- Automatic distribution upon winner selection
- Platform fee collection on completion
- No fund withdrawal without completion

## 🧪 Testing

### Run Tests
```bash
clarinet test
clarinet console
```

### Test Scenarios
- Challenge creation with various parameters
- Solution submission and validation
- Voting system functionality
- Judge assignment and evaluation
- Prize distribution mechanics
- Error handling and edge cases

## 🌟 Use Cases

### 🎓 Academic Research
- University AI competitions
- Research paper implementations
- Student project showcases
- Academic collaboration

### 🏢 Corporate Innovation
- Employee innovation challenges
- Product development contests
- AI solution hackathons
- Internal skill building

### 🌍 Open Source Community
- Public AI challenges
- Algorithm optimization contests
- Community-driven development
- Knowledge sharing initiatives

### 💼 Professional Development
- Portfolio building
- Skill demonstration
- Networking opportunities
- Career advancement

## 🤝 Contributing

### Development Setup
```bash
git clone <repository>
cd AI-Innovation-Challenge-Platform
npm install
clarinet check
```

### Contribution Guidelines
- Follow Clarity best practices
- Include comprehensive tests
- Update documentation
- Consider security implications

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Stacks Foundation** for the blockchain infrastructure
- **Clarinet Team** for the development tools
- **AI Community** for inspiration and feedback

---

**🚀 Ready to revolutionize AI innovation challenges on the blockchain!**

*Built with ❤️ for the AI developer community*
