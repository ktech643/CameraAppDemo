//
//  DrillsViewController.swift
//  ComposeIQ
//
//  Drill selection and management interface
//

import UIKit

class DrillsViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var delegate: DrillsViewControllerDelegate?
    private let drillManager = DrillManager.shared
    
    // MARK: - UI Components
    
    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .grouped)
        table.backgroundColor = .systemGroupedBackground
        return table
    }()
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemTeal
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Practice Drills"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Select a composition exercise to practice"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.9)
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Data
    
    private let difficulties: [DrillDifficulty] = [.beginner, .intermediate, .advanced]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupNavigationBar()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(subtitleLabel)
        view.addSubview(tableView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Header view
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 100),
            
            // Title label
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -8),
            
            // Subtitle label
            subtitleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -20),
            
            // Table view
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(DrillTableViewCell.self, forCellReuseIdentifier: "DrillCell")
        tableView.separatorStyle = .none
    }
    
    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Close",
            style: .plain,
            target: self,
            action: #selector(closeButtonTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Clear",
            style: .plain,
            target: self,
            action: #selector(clearDrillTapped)
        )
        
        navigationController?.navigationBar.isHidden = true
    }
    
    // MARK: - Actions
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func clearDrillTapped() {
        delegate?.didClearDrill()
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource

extension DrillsViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return difficulties.count + 1 // +1 for the clear section
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section < difficulties.count {
            let difficulty = difficulties[section]
            return drillManager.getDrillsByDifficulty(difficulty).count
        } else {
            return 2 // Clear and Close buttons
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section < difficulties.count {
            return difficulties[section].rawValue
        } else {
            return "Actions"
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DrillCell", for: indexPath) as! DrillTableViewCell
        
        if indexPath.section < difficulties.count {
            let difficulty = difficulties[indexPath.section]
            let drills = drillManager.getDrillsByDifficulty(difficulty)
            let drill = drills[indexPath.row]
            cell.configure(with: drill)
        } else {
            // Action buttons
            if indexPath.row == 0 {
                cell.configureAsActionButton(title: "Clear Active Drill", color: .systemRed)
            } else {
                cell.configureAsActionButton(title: "Close", color: .systemBlue)
            }
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension DrillsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section < difficulties.count {
            let difficulty = difficulties[indexPath.section]
            let drills = drillManager.getDrillsByDifficulty(difficulty)
            let drill = drills[indexPath.row]
            delegate?.didSelectDrill(drill)
            dismiss(animated: true)
        } else {
            // Action buttons
            if indexPath.row == 0 {
                clearDrillTapped()
            } else {
                closeButtonTapped()
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - Custom Table View Cell

class DrillTableViewCell: UITableViewCell {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        return label
    }()
    
    private let difficultyBadge: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        return view
    }()
    
    private let difficultyLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    private func setupCell() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(difficultyBadge)
        difficultyBadge.addSubview(difficultyLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        difficultyBadge.translatesAutoresizingMaskIntoConstraints = false
        difficultyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: difficultyBadge.leadingAnchor, constant: -8),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12),
            
            difficultyBadge.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            difficultyBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            difficultyBadge.widthAnchor.constraint(equalToConstant: 80),
            difficultyBadge.heightAnchor.constraint(equalToConstant: 24),
            
            difficultyLabel.centerXAnchor.constraint(equalTo: difficultyBadge.centerXAnchor),
            difficultyLabel.centerYAnchor.constraint(equalTo: difficultyBadge.centerYAnchor)
        ])
    }
    
    func configure(with drill: PracticeDrill) {
        titleLabel.text = drill.title
        descriptionLabel.text = drill.instruction
        difficultyLabel.text = drill.difficulty.rawValue
        difficultyBadge.backgroundColor = drill.difficulty.color
        
        // Add selection indicator if drill is active
        if drill.isActive {
            accessoryType = .checkmark
            backgroundColor = UIColor.systemTeal.withAlphaComponent(0.1)
        } else {
            accessoryType = .none
            backgroundColor = .systemBackground
        }
    }
    
    func configureAsActionButton(title: String, color: UIColor) {
        titleLabel.text = title
        titleLabel.textColor = color
        descriptionLabel.text = ""
        difficultyBadge.isHidden = true
        accessoryType = .none
    }
}