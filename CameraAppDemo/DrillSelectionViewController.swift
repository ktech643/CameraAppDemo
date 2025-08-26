//
//  DrillSelectionViewController.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import UIKit

class DrillSelectionViewController: UIViewController {
    
    weak var delegate: DrillSelectionDelegate?
    
    private var tableView: UITableView!
    private var drills: [PracticeDrill] = []
    private var filteredDrills: [PracticeDrill] = []
    private var selectedCategory: PracticeDrill.DrillCategory?
    private var selectedDifficulty: PracticeDrill.DrillDifficulty?
    
    // UI Components
    private var headerView: UIView!
    private var titleLabel: UILabel!
    private var closeButton: UIButton!
    private var filterStackView: UIStackView!
    private var categorySegmentedControl: UISegmentedControl!
    private var difficultySegmentedControl: UISegmentedControl!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupData()
        setupUI()
        setupConstraints()
        applyFilters()
    }
    
    private func setupData() {
        drills = PracticeDrill.library
        filteredDrills = drills
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
        
        setupHeaderView()
        setupFilterControls()
        setupTableView()
    }
    
    private func setupHeaderView() {
        headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .black
        view.addSubview(headerView)
        
        titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Practice Drills"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        headerView.addSubview(titleLabel)
        
        closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setTitle("✕", for: .normal)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        headerView.addSubview(closeButton)
    }
    
    private func setupFilterControls() {
        filterStackView = UIStackView()
        filterStackView.translatesAutoresizingMaskIntoConstraints = false
        filterStackView.axis = .vertical
        filterStackView.spacing = 12
        filterStackView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        filterStackView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        filterStackView.isLayoutMarginsRelativeArrangement = true
        view.addSubview(filterStackView)
        
        // Category filter
        let categoryLabel = UILabel()
        categoryLabel.text = "Category"
        categoryLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        categoryLabel.textColor = .white
        filterStackView.addArrangedSubview(categoryLabel)
        
        let categories = ["All"] + PracticeDrill.DrillCategory.allCases.map { $0.rawValue }
        categorySegmentedControl = UISegmentedControl(items: categories)
        categorySegmentedControl.selectedSegmentIndex = 0
        categorySegmentedControl.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        categorySegmentedControl.selectedSegmentTintColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        categorySegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        categorySegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        categorySegmentedControl.addTarget(self, action: #selector(categoryChanged), for: .valueChanged)
        filterStackView.addArrangedSubview(categorySegmentedControl)
        
        // Difficulty filter
        let difficultyLabel = UILabel()
        difficultyLabel.text = "Difficulty"
        difficultyLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        difficultyLabel.textColor = .white
        filterStackView.addArrangedSubview(difficultyLabel)
        
        let difficulties = ["All"] + PracticeDrill.DrillDifficulty.allCases.map { $0.rawValue }
        difficultySegmentedControl = UISegmentedControl(items: difficulties)
        difficultySegmentedControl.selectedSegmentIndex = 0
        difficultySegmentedControl.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        difficultySegmentedControl.selectedSegmentTintColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        difficultySegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        difficultySegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        difficultySegmentedControl.addTarget(self, action: #selector(difficultyChanged), for: .valueChanged)
        filterStackView.addArrangedSubview(difficultySegmentedControl)
    }
    
    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(DrillTableViewCell.self, forCellReuseIdentifier: "DrillCell")
        view.addSubview(tableView)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Header view
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            // Title label
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            // Close button
            closeButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            closeButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 30),
            closeButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Filter stack view
            filterStackView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            filterStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            // Table view
            tableView.topAnchor.constraint(equalTo: filterStackView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func categoryChanged() {
        let index = categorySegmentedControl.selectedSegmentIndex
        if index == 0 {
            selectedCategory = nil
        } else {
            selectedCategory = PracticeDrill.DrillCategory.allCases[index - 1]
        }
        applyFilters()
    }
    
    @objc private func difficultyChanged() {
        let index = difficultySegmentedControl.selectedSegmentIndex
        if index == 0 {
            selectedDifficulty = nil
        } else {
            selectedDifficulty = PracticeDrill.DrillDifficulty.allCases[index - 1]
        }
        applyFilters()
    }
    
    private func applyFilters() {
        filteredDrills = drills.filter { drill in
            let categoryMatch = selectedCategory == nil || drill.category == selectedCategory
            let difficultyMatch = selectedDifficulty == nil || drill.difficulty == selectedDifficulty
            return categoryMatch && difficultyMatch
        }
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension DrillSelectionViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredDrills.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DrillCell", for: indexPath) as! DrillTableViewCell
        let drill = filteredDrills[indexPath.row]
        cell.configure(with: drill)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension DrillSelectionViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let drill = filteredDrills[indexPath.row]
        delegate?.didSelectDrill(drill)
        dismiss(animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}

// MARK: - DrillTableViewCell

class DrillTableViewCell: UITableViewCell {
    
    private var titleLabel: UILabel!
    private var instructionLabel: UILabel!
    private var categoryLabel: UILabel!
    private var difficultyLabel: UILabel!
    private var guidesLabel: UILabel!
    private var containerView: UIView!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        containerView.layer.cornerRadius = 12
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        contentView.addSubview(containerView)
        
        titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
        containerView.addSubview(titleLabel)
        
        instructionLabel = UILabel()
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        instructionLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        instructionLabel.numberOfLines = 2
        containerView.addSubview(instructionLabel)
        
        categoryLabel = UILabel()
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        categoryLabel.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        containerView.addSubview(categoryLabel)
        
        difficultyLabel = UILabel()
        difficultyLabel.translatesAutoresizingMaskIntoConstraints = false
        difficultyLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        difficultyLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        containerView.addSubview(difficultyLabel)
        
        guidesLabel = UILabel()
        guidesLabel.translatesAutoresizingMaskIntoConstraints = false
        guidesLabel.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        guidesLabel.textColor = UIColor.white.withAlphaComponent(0.5)
        containerView.addSubview(guidesLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            instructionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            instructionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            instructionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            categoryLabel.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 8),
            categoryLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            difficultyLabel.centerYAnchor.constraint(equalTo: categoryLabel.centerYAnchor),
            difficultyLabel.leadingAnchor.constraint(equalTo: categoryLabel.trailingAnchor, constant: 16),
            
            guidesLabel.centerYAnchor.constraint(equalTo: categoryLabel.centerYAnchor),
            guidesLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            guidesLabel.leadingAnchor.constraint(greaterThanOrEqualTo: difficultyLabel.trailingAnchor, constant: 16)
        ])
    }
    
    func configure(with drill: PracticeDrill) {
        titleLabel.text = drill.title
        instructionLabel.text = drill.instruction
        categoryLabel.text = drill.category.rawValue
        difficultyLabel.text = drill.difficulty.rawValue
        
        let guideNames = drill.suggestedGuides.map { $0.shortName }.joined(separator: ", ")
        guidesLabel.text = guideNames.isEmpty ? "No guides" : guideNames
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        
        UIView.animate(withDuration: 0.1) {
            self.containerView.backgroundColor = highlighted ? 
                UIColor.white.withAlphaComponent(0.2) : 
                UIColor.white.withAlphaComponent(0.1)
            self.transform = highlighted ? 
                CGAffineTransform(scaleX: 0.98, y: 0.98) : 
                .identity
        }
    }
}