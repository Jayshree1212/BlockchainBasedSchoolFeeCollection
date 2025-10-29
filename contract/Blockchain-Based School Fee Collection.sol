// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Blockchain-Based School Fee Collection
 * @dev Smart contract for managing school fee payments with transparency and automation
 */
contract Project {
    
    // Structure to store student information
    struct Student {
        string name;
        uint256 totalFeesRequired;
        uint256 feesPaid;
        bool isEnrolled;
        uint256 enrollmentDate;
    }
    
    // Mapping from student ID to Student struct
    mapping(uint256 => Student) public students;
    
    // Mapping to track payment history
    mapping(uint256 => uint256[]) public paymentHistory;
    
    // School admin address
    address public schoolAdmin;
    
    // Total fees collected
    uint256 public totalFeesCollected;
    
    // Events
    event StudentEnrolled(uint256 indexed studentId, string name, uint256 totalFees);
    event FeesPaid(uint256 indexed studentId, uint256 amount, uint256 timestamp);
    event FeesWithdrawn(address indexed admin, uint256 amount);
    
    // Modifiers
    modifier onlyAdmin() {
        require(msg.sender == schoolAdmin, "Only admin can perform this action");
        _;
    }
    
    modifier studentExists(uint256 _studentId) {
        require(students[_studentId].isEnrolled, "Student not enrolled");
        _;
    }
    
    constructor() {
        schoolAdmin = msg.sender;
    }
    
    /**
     * @dev Function 1: Enroll a new student with their fee requirements
     * @param _studentId Unique identifier for the student
     * @param _name Name of the student
     * @param _totalFees Total fees required for the academic period
     */
    function enrollStudent(
        uint256 _studentId,
        string memory _name,
        uint256 _totalFees
    ) public onlyAdmin {
        require(!students[_studentId].isEnrolled, "Student already enrolled");
        require(_totalFees > 0, "Total fees must be greater than zero");
        
        students[_studentId] = Student({
            name: _name,
            totalFeesRequired: _totalFees,
            feesPaid: 0,
            isEnrolled: true,
            enrollmentDate: block.timestamp
        });
        
        emit StudentEnrolled(_studentId, _name, _totalFees);
    }
    
    /**
     * @dev Function 2: Pay fees for a student (can be partial or full payment)
     * @param _studentId ID of the student making the payment
     */
    function payFees(uint256 _studentId) public payable studentExists(_studentId) {
        require(msg.value > 0, "Payment amount must be greater than zero");
        
        Student storage student = students[_studentId];
        uint256 remainingFees = student.totalFeesRequired - student.feesPaid;
        
        require(remainingFees > 0, "Fees already paid in full");
        require(msg.value <= remainingFees, "Payment exceeds remaining fees");
        
        student.feesPaid += msg.value;
        totalFeesCollected += msg.value;
        paymentHistory[_studentId].push(msg.value);
        
        emit FeesPaid(_studentId, msg.value, block.timestamp);
    }
    
    /**
     * @dev Function 3: Get student fee status and remaining balance
     * @param _studentId ID of the student
     * @return name Student name
     * @return totalFees Total fees required
     * @return paidFees Amount already paid
     * @return remainingFees Amount still due
     * @return isFullyPaid Whether fees are paid in full
     */
    function getStudentFeeStatus(uint256 _studentId) 
        public 
        view 
        studentExists(_studentId)
        returns (
            string memory name,
            uint256 totalFees,
            uint256 paidFees,
            uint256 remainingFees,
            bool isFullyPaid
        ) 
    {
        Student memory student = students[_studentId];
        remainingFees = student.totalFeesRequired - student.feesPaid;
        isFullyPaid = (remainingFees == 0);
        
        return (
            student.name,
            student.totalFeesRequired,
            student.feesPaid,
            remainingFees,
            isFullyPaid
        );
    }
    
    /**
     * @dev Withdraw collected fees (only admin)
     * @param _amount Amount to withdraw
     */
    function withdrawFees(uint256 _amount) public onlyAdmin {
        require(_amount <= address(this).balance, "Insufficient contract balance");
        
        payable(schoolAdmin).transfer(_amount);
        emit FeesWithdrawn(schoolAdmin, _amount);
    }
    
    /**
     * @dev Get payment history for a student
     * @param _studentId ID of the student
     * @return Array of payment amounts
     */
    function getPaymentHistory(uint256 _studentId) 
        public 
        view 
        studentExists(_studentId)
        returns (uint256[] memory) 
    {
        return paymentHistory[_studentId];
    }
    
    /**
     * @dev Get contract balance
     * @return Current balance in the contract
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
