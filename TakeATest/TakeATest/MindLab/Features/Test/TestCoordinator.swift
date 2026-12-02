//
//  TestCoordinator.swift
//  MindLab
//

import UIKit

final class TestCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let navigationController: UINavigationController
    private let container: DependencyContainer

    init(navigationController: UINavigationController, container: DependencyContainer) {
        self.navigationController = navigationController
        self.container = container
    }

    func start() {
        startList()
    }

    func startList(initialCategoryId: String? = nil) {
        let vm = TestListViewModel(repository: container.testRepository, initialCategoryId: initialCategoryId)
        let vc = TestListViewController(viewModel: vm)
        vc.onSelectTest = { [weak self] id, source in self?.startDetail(testId: id, source: source) }
        navigationController.pushViewController(vc, animated: true)
    }

    func startDetail(testId: String, source: FileOpenSource? = nil) {
        let vm = TestDetailViewModel(testId: testId, repository: container.testRepository)
        let vc = TestDetailViewController(viewModel: vm)
        vc.fileOpenSource = source
        vc.onStart = { [weak self] test in self?.startQuiz(test: test) }
        navigationController.pushViewController(vc, animated: true)
    }

    func startQuiz(test: TestItem) {
        guard !(navigationController.topViewController is QuizPreparationViewController),
              !(navigationController.topViewController is QuizViewController) else { return }
        let vm = QuizViewModel(
            test: test,
            repository: container.testRepository,
            scoring: container.testScoring,
            history: container.historyRepository
        )
        let preparation = QuizPreparationViewController(viewModel: vm)
        preparation.hidesBottomBarWhenPushed = true
        preparation.onReady = { [weak self, weak preparation] in
            guard let self, let preparation else { return }
            let quiz = QuizViewController(viewModel: vm)
            quiz.hidesBottomBarWhenPushed = true
            quiz.onFinished = { [weak self] result in self?.showResult(result) }
            var stack = self.navigationController.viewControllers
            guard stack.last === preparation else { return }
            stack[stack.count - 1] = quiz
            self.navigationController.setViewControllers(stack, animated: true)
        }
        navigationController.pushViewController(preparation, animated: true)
    }

    func showResult(_ result: TestResult) {
        let vm = TestResultViewModel(result: result, repository: container.testRepository)
        let vc = TestResultViewController(viewModel: vm)
        vc.onRetake = { [weak self] in
            self?.startDetail(testId: result.testId)
        }
        vc.onOpenRecommended = { [weak self] id in
            self?.startDetail(testId: id)
        }
        vc.onBackHome = { [weak self] in
            guard let self else { return }
            if let home = self.navigationController.viewControllers.first(where: { $0 is PsychHomeViewController }) {
                self.navigationController.popToViewController(home, animated: true)
            } else {
                self.navigationController.popToRootViewController(animated: true)
            }
        }

        // 测试完成后移除准备页、答题页和详情页。这样结果页无论点击返回
        // 还是使用系统右滑手势，都会直接回到心理测试首页。
        if let home = navigationController.viewControllers.first(where: { $0 is PsychHomeViewController }) {
            navigationController.setViewControllers([home, vc], animated: true)
        } else if let root = navigationController.viewControllers.first {
            navigationController.setViewControllers([root, vc], animated: true)
        } else {
            navigationController.setViewControllers([vc], animated: true)
        }
    }
}
