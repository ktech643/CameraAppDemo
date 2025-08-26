//
//  DrillInstructionView.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import UIKit

class DrillInstructionView: UIView {
    
    private let drill: PracticeDrill
    private var containerView: UIView!
    private var titleLabel: UILabel!
    private var instructionLabel: UILabel!
    private var guideIndicatorsStackView: UIStackView!
    private var dismissButton: UIButton!
    
    init(drill: PracticeDrill) {
        self.drill = drill
        super.init(frame: .zero)
        setupUI()
        setupConstraints()
        animateIn()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        // Container with blur effect
        containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 2
        containerView.layer.borderColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0).cgColor
        addSubview(containerView)
        
        // Add subtle shadow
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowOpacity = 0.3
        containerView.layer.shadowRadius = 8
        
        // Title label
        titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = drill.title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
        titleLabel.textAlignment = .left
        containerView.addSubview(titleLabel)
        
        // Instruction label
        instructionLabel = UILabel()
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.text = drill.instruction
        instructionLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        instructionLabel.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        instructionLabel.numberOfLines = 0
        instructionLabel.textAlignment = .left
        containerView.addSubview(instructionLabel)
        
        // Guide indicators
        setupGuideIndicators()
        
        // Dismiss button
        dismissButton = UIButton(type: .system)
        dismissButton.translatesAutoresizingMaskIntoConstraints = false
        dismissButton.setTitle("✕", for: .normal)
        dismissButton.setTitleColor(UIColor.white.withAlphaComponent(0.7), for: .normal)
        dismissButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        dismissButton.addTarget(self, action: #selector(dismissButtonTapped), for: .touchUpInside)
        containerView.addSubview(dismissButton)
    }
    
    private func setupGuideIndicators() {
        guideIndicatorsStackView = UIStackView()
        guideIndicatorsStackView.translatesAutoresizingMaskIntoConstraints = false
        guideIndicatorsStackView.axis = .horizontal
        guideIndicatorsStackView.spacing = 8
        guideIndicatorsStackView.alignment = .center
        containerView.addSubview(guideIndicatorsStackView)
        
        if !drill.suggestedGuides.isEmpty {
            let suggestedLabel = UILabel()
            suggestedLabel.text = "Suggested guides:"
            suggestedLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            suggestedLabel.textColor = UIColor.white.withAlphaComponent(0.7)
            guideIndicatorsStackView.addArrangedSubview(suggestedLabel)
            
            for guide in drill.suggestedGuides {
                let guideButton = createGuideIndicator(for: guide)
                guideIndicatorsStackView.addArrangedSubview(guideButton)
            }
        }
    }
    
    private func createGuideIndicator(for guide: CompositionGuide) -> UIView {
        let button = UIButton(type: .system)
        button.setTitle(guide.shortName, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        button.backgroundColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 0.3)
        button.layer.cornerRadius = 8
        button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        button.isUserInteractionEnabled = false
        
        return button
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            dismissButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            dismissButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            dismissButton.widthAnchor.constraint(equalToConstant: 24),
            dismissButton.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: dismissButton.leadingAnchor, constant: -8),
            
            instructionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            instructionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            instructionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            guideIndicatorsStackView.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 12),
            guideIndicatorsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            guideIndicatorsStackView.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -16),
            guideIndicatorsStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    @objc private func dismissButtonTapped() {
        animateOut()
    }
    
    private func animateIn() {
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.8, y: 0.8).translatedBy(x: 0, y: -20)
        
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [.curveEaseOut], animations: {
            self.alpha = 1
            self.transform = .identity
        })
    }
    
    private func animateOut() {
        UIView.animate(withDuration: 0.3, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9).translatedBy(x: 0, y: -10)
        }) { _ in
            self.removeFromSuperview()
        }
    }
    
    // Auto-dismiss after delay
    func startAutoDismissTimer() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.animateOut()
        }
    }
}

// MARK: - DrillInstructionView Extensions

extension DrillInstructionView {
    
    /// Show additional drill details in an expanded view
    func showExpandedDetails() {
        let detailView = DrillDetailView(drill: drill)
        detailView.translatesAutoresizingMaskIntoConstraints = false
        
        if let parentView = superview {
            parentView.addSubview(detailView)
            
            NSLayoutConstraint.activate([
                detailView.topAnchor.constraint(equalTo: bottomAnchor, constant: 8),
                detailView.leadingAnchor.constraint(equalTo: leadingAnchor),
                detailView.trailingAnchor.constraint(equalTo: trailingAnchor),
                detailView.heightAnchor.constraint(equalToConstant: 120)
            ])
        }
    }
}

// MARK: - DrillDetailView

class DrillDetailView: UIView {
    
    private let drill: PracticeDrill
    
    init(drill: PracticeDrill) {
        self.drill = drill
        super.init(frame: .zero)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.7)
        layer.cornerRadius = 12
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let descriptionLabel = UILabel()
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = drill.description
        descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        descriptionLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        descriptionLabel.numberOfLines = 0
        contentView.addSubview(descriptionLabel)
        
        let categoryDifficultyLabel = UILabel()
        categoryDifficultyLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryDifficultyLabel.text = "\(drill.category.rawValue) • \(drill.difficulty.rawValue)"
        categoryDifficultyLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        categoryDifficultyLabel.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        contentView.addSubview(categoryDifficultyLabel)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            categoryDifficultyLabel.topAnchor.constraint(equalTo: contentView.topAnchor),
            categoryDifficultyLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoryDifficultyLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            descriptionLabel.topAnchor.constraint(equalTo: categoryDifficultyLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
}