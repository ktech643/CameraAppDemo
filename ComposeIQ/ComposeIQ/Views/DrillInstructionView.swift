//
//  DrillInstructionView.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import UIKit

protocol DrillInstructionViewDelegate: AnyObject {
    func drillInstructionViewDidDismiss(_ view: DrillInstructionView)
}

class DrillInstructionView: UIView {
    
    // MARK: - Properties
    
    weak var delegate: DrillInstructionViewDelegate?
    
    var drill: PracticeDrill? {
        didSet {
            updateContent()
        }
    }
    
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let instructionsLabel = UILabel()
    private let difficultyBadge = UILabel()
    private let closeButton = UIButton(type: .system)
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        // Container with blur effect
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = UIColor.black.withAlphaComponent(0.85)
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(red: 0.0, green: 0.7, blue: 0.7, alpha: 0.5).cgColor
        addSubview(containerView)
        
        // Title label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        containerView.addSubview(titleLabel)
        
        // Description label
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .systemFont(ofSize: 14, weight: .medium)
        descriptionLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        descriptionLabel.numberOfLines = 0
        containerView.addSubview(descriptionLabel)
        
        // Instructions label
        instructionsLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionsLabel.font = .systemFont(ofSize: 14, weight: .regular)
        instructionsLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        instructionsLabel.numberOfLines = 0
        containerView.addSubview(instructionsLabel)
        
        // Difficulty badge
        difficultyBadge.translatesAutoresizingMaskIntoConstraints = false
        difficultyBadge.font = .systemFont(ofSize: 12, weight: .semibold)
        difficultyBadge.textColor = .white
        difficultyBadge.textAlignment = .center
        difficultyBadge.layer.cornerRadius = 12
        difficultyBadge.layer.masksToBounds = true
        containerView.addSubview(difficultyBadge)
        
        // Close button
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: config), for: .normal)
        closeButton.tintColor = UIColor.white.withAlphaComponent(0.8)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        containerView.addSubview(closeButton)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            closeButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            closeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            closeButton.widthAnchor.constraint(equalToConstant: 30),
            closeButton.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -12),
            
            difficultyBadge.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            difficultyBadge.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            difficultyBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 80),
            difficultyBadge.heightAnchor.constraint(equalToConstant: 24),
            
            descriptionLabel.topAnchor.constraint(equalTo: difficultyBadge.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            instructionsLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 12),
            instructionsLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            instructionsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            instructionsLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    // MARK: - Content Update
    
    private func updateContent() {
        guard let drill = drill else { return }
        
        titleLabel.text = drill.title
        descriptionLabel.text = drill.description
        instructionsLabel.text = drill.instructions
        
        // Update difficulty badge
        difficultyBadge.text = drill.difficulty.rawValue.uppercased()
        
        switch drill.difficulty {
        case .beginner:
            difficultyBadge.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
        case .intermediate:
            difficultyBadge.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.8)
        case .advanced:
            difficultyBadge.backgroundColor = UIColor.systemRed.withAlphaComponent(0.8)
        }
    }
    
    // MARK: - Actions
    
    @objc private func closeButtonTapped() {
        delegate?.drillInstructionViewDidDismiss(self)
    }
}