//
//  DrillsListViewController.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import UIKit

protocol DrillsListViewControllerDelegate: AnyObject {
    func drillsListViewController(_ controller: DrillsListViewController, didSelectDrill drill: PracticeDrill)
}

class DrillsListViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var delegate: DrillsListViewControllerDelegate?
    
    private var tableView: UITableView!
    private var segmentedControl: UISegmentedControl!
    
    private var drills: [PracticeDrill] = PracticeDrill.drills
    private var filteredDrills: [PracticeDrill] = PracticeDrill.drills
    
    private var selectedFilter: FilterType = .all
    
    private enum FilterType {
        case all
        case difficulty(PracticeDrill.Difficulty)
        case category(PracticeDrill.Category)
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        filterDrills()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Navigation setup
        title = "Practice Drills"
        navigationItem.largeTitleDisplayMode = .never
        
        // Create filter segmented control
        segmentedControl = UISegmentedControl(items: ["All", "Difficulty", "Category"])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        navigationItem.titleView = segmentedControl
        
        // Create table view
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(DrillTableViewCell.self, forCellReuseIdentifier: "DrillCell")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        view.addSubview(tableView)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    
    @objc private func filterChanged() {
        switch segmentedControl.selectedSegmentIndex {
        case 0:
            showAllDrills()
        case 1:
            showDifficultyFilter()
        case 2:
            showCategoryFilter()
        default:
            break
        }
    }
    
    private func showAllDrills() {
        selectedFilter = .all
        filterDrills()
    }
    
    private func showDifficultyFilter() {
        let actionSheet = UIAlertController(title: "Select Difficulty", message: nil, preferredStyle: .actionSheet)
        
        for difficulty in PracticeDrill.Difficulty.allCases {
            actionSheet.addAction(UIAlertAction(title: difficulty.rawValue, style: .default) { [weak self] _ in
                self?.selectedFilter = .difficulty(difficulty)
                self?.filterDrills()
            })
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            self?.segmentedControl.selectedSegmentIndex = 0
            self?.showAllDrills()
        })
        
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = segmentedControl
            popover.sourceRect = segmentedControl.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    private func showCategoryFilter() {
        let actionSheet = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        for category in PracticeDrill.Category.allCases {
            actionSheet.addAction(UIAlertAction(title: category.rawValue, style: .default) { [weak self] _ in
                self?.selectedFilter = .category(category)
                self?.filterDrills()
            })
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            self?.segmentedControl.selectedSegmentIndex = 0
            self?.showAllDrills()
        })
        
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = segmentedControl
            popover.sourceRect = segmentedControl.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    private func filterDrills() {
        switch selectedFilter {
        case .all:
            filteredDrills = drills
        case .difficulty(let difficulty):
            filteredDrills = PracticeDrill.drillsForDifficulty(difficulty)
        case .category(let category):
            filteredDrills = PracticeDrill.drillsForCategory(category)
        }
        
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension DrillsListViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredDrills.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DrillCell", for: indexPath) as! DrillTableViewCell
        cell.configure(with: filteredDrills[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension DrillsListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedDrill = filteredDrills[indexPath.row]
        delegate?.drillsListViewController(self, didSelectDrill: selectedDrill)
    }
}

// MARK: - DrillTableViewCell

class DrillTableViewCell: UITableViewCell {
    
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let difficultyBadge = UILabel()
    private let categoryLabel = UILabel()
    private let guideIconView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        // Title label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 0
        contentView.addSubview(titleLabel)
        
        // Description label
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .systemFont(ofSize: 14, weight: .regular)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2
        contentView.addSubview(descriptionLabel)
        
        // Difficulty badge
        difficultyBadge.translatesAutoresizingMaskIntoConstraints = false
        difficultyBadge.font = .systemFont(ofSize: 11, weight: .semibold)
        difficultyBadge.textColor = .white
        difficultyBadge.textAlignment = .center
        difficultyBadge.layer.cornerRadius = 10
        difficultyBadge.layer.masksToBounds = true
        contentView.addSubview(difficultyBadge)
        
        // Category label
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.font = .systemFont(ofSize: 12, weight: .medium)
        categoryLabel.textColor = .tertiaryLabel
        contentView.addSubview(categoryLabel)
        
        // Guide icon
        guideIconView.translatesAutoresizingMaskIntoConstraints = false
        guideIconView.contentMode = .scaleAspectFit
        guideIconView.tintColor = UIColor(red: 0.0, green: 0.7, blue: 0.7, alpha: 1.0)
        contentView.addSubview(guideIconView)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: guideIconView.leadingAnchor, constant: -12),
            
            difficultyBadge.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            difficultyBadge.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            difficultyBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 70),
            difficultyBadge.heightAnchor.constraint(equalToConstant: 20),
            
            categoryLabel.centerYAnchor.constraint(equalTo: difficultyBadge.centerYAnchor),
            categoryLabel.leadingAnchor.constraint(equalTo: difficultyBadge.trailingAnchor, constant: 8),
            
            descriptionLabel.topAnchor.constraint(equalTo: difficultyBadge.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            guideIconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            guideIconView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            guideIconView.widthAnchor.constraint(equalToConstant: 30),
            guideIconView.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    func configure(with drill: PracticeDrill) {
        titleLabel.text = drill.title
        descriptionLabel.text = drill.description
        categoryLabel.text = drill.category.rawValue
        
        // Configure difficulty badge
        difficultyBadge.text = drill.difficulty.rawValue
        switch drill.difficulty {
        case .beginner:
            difficultyBadge.backgroundColor = .systemGreen
        case .intermediate:
            difficultyBadge.backgroundColor = .systemOrange
        case .advanced:
            difficultyBadge.backgroundColor = .systemRed
        }
        
        // Configure guide icon
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        guideIconView.image = UIImage(systemName: drill.suggestedGuide.icon, withConfiguration: config)
    }
}