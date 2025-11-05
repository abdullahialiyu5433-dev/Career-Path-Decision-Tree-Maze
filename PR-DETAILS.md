## Summary

This PR introduces two core smart contracts for the Career Path Decision Tree Maze system, a blockchain-based career guidance platform that transforms decision paralysis into permanent on-chain records.

## Contracts Added

### 1. Mentor Advice Normalizer (`mentor-advice-normalizer.clar`)

A sophisticated system for aggregating conflicting career wisdom into actionable confusion.

**Features Implemented:**
- **Advice Submission System**: Submit career advice with confidence scores (0-100) and categorization
- **Mentor Reputation Tracking**: Automatic calculation of mentor statistics and reputation scores
- **Rating Mechanism**: Community-driven advice quality assessment (1-5 star ratings)
- **Conflict Detection**: Mark and track contradictory advice pairs with resolution workflow
- **Category Consensus**: Calculate consensus levels across different advice categories
- **Global Analytics**: Track overall advice quality and confidence metrics

**Key Functions:**
- `submit-advice`: Record mentor advice with confidence scoring
- `rate-advice`: Rate existing advice quality
- `mark-conflict`: Identify contradictory advice
- `get-advice`: Retrieve advice details
- `calculate-overall-consensus`: Compute system-wide consensus metrics

### 2. Title Inflation Adjuster (`title-inflation-adjuster.clar`)

A normalization engine that converts inflated job titles to realistic experience levels.

**Features Implemented:**
- **Title Registry**: Store job titles with normalized seniority levels (Junior to Distinguished)
- **Inflation Scoring**: Quantify title inflation on a 0-100 scale
- **Industry Tracking**: Monitor inflation trends across different industries
- **Verification System**: Community verification requiring 3+ confirmations
- **Title Comparison**: Direct equivalence analysis between different titles
- **User Reputation**: Track submission quality and reputation scores
- **Level Statistics**: Aggregate data on each seniority level

**Key Functions:**
- `register-title`: Add new title mappings
- `verify-title`: Verify existing title entries
- `compare-titles`: Calculate equivalence between titles
- `calculate-normalized-level`: Adjust levels based on inflation
- `is-title-inflated`: Check if title exceeds inflation threshold

## Technical Implementation

### Data Structures
- **Maps**: Efficient key-value storage for registry, statistics, and relationships
- **Data Variables**: Global state tracking for counters and thresholds
- **Complex Types**: Multi-field tuples for rich data representation

### Safety & Validation
- Comprehensive input validation with descriptive error codes
- Authorization checks for sensitive operations
- Overflow protection in calculations
- Existence verification before operations

### Architecture Principles
- No cross-contract dependencies (standalone contracts)
- No trait usage (simple, direct implementations)
- Clean separation of read-only and state-changing functions
- Private helper functions for code organization

## Code Quality

- **Lines of Code**: 273 lines (mentor-advice-normalizer), 368 lines (title-inflation-adjuster)
- **Syntax Validation**: ✅ Passes `clarinet check` with 0 errors
- **Clarity Best Practices**: Follows idiomatic patterns
- **Documentation**: Comprehensive inline comments

## Testing

Contracts validated using:
```bash
clarinet check
```

Result: ✅ 2 contracts checked successfully

## Contract Owner Rights

Both contracts implement owner-only administrative functions:
- Update consensus/inflation thresholds
- System configuration management

## Use Cases

### Mentor Advice Normalizer
1. Mentors submit career advice with confidence levels
2. Community rates and validates advice quality
3. System identifies contradictory guidance
4. Users query consensus on specific career topics
5. Track mentor reputation over time

### Title Inflation Adjuster
1. Users submit job title mappings with inflation scores
2. Community verifies title accuracy (3+ verifications)
3. Compare equivalent titles across companies
4. Normalize inflated titles to realistic levels
5. Track industry-specific inflation trends

## Future Enhancements

Potential extensions (not in this PR):
- Token rewards for high-quality submissions
- Advanced analytics and visualization
- Integration with external career data sources
- Machine learning for automatic inflation detection

## Notes

These contracts represent a pragmatic approach to the overwhelming complexity of modern career planning, acknowledging that sometimes the best solution is to map the chaos rather than eliminate it.

---

**Deployed Status**: Ready for devnet testing  
**Dependencies**: None  
**Breaking Changes**: N/A (initial implementation)
