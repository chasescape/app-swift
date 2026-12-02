import Foundation
import HelaGuadSDK

/// 埋点 `activity_state` / `open_entrance` 文案（与健康守护官 CSV 四张黄底模块一致）
enum HGAnalyticsState {
    enum Guide {
        static let splashShow = /*启动页展示*/"2SNtVC+yAdYVgH272luB4A==".lb_decrypt()
        static let disclaimerShow = /*免责声明-展示*/"FdxLwQvPInLZIrI792NpO1dftr3VGDpUYhMbJag8IW8=".lb_decrypt()
        static let disclaimerAccept = /*我已知晓-点击*/"wtbeFUbVTUMhSCaOEzoyHCufL6k1/qS+PN5XFSfiLx4=".lb_decrypt()
        static let objectString1Key = /*object_string1*/"fXQnR6J0QMjINpjnKNM4vw==".lb_decrypt()

        static let onboardingShows = [
            /*引导页1-展示*/"EMuPaktog8BMkSsPdHW7FSIgvFF48RBeff9hO3ZyKK8=".lb_decrypt(),
            /*引导页2-展示*/"toUyimENAQo/TaZdAJTIUG8Bpf4igA7V0OurPecQqNw=".lb_decrypt(),
            /*引导页3-展示*/"SKVVjg7gJZVZgkUrrBxhVVY+D7kZYdlTaiax9HBR0RI=".lb_decrypt(),
        ]
        static let onboardingClicks = [
            /*引导页1-点击*/"lE8MvkFvo5neA+dRIrcSnuF+IhAHL6PCnQHmPYmu9P4=".lb_decrypt(),
            /*引导页2-点击*/"yahPaBb/baGnaym139McNhq8Fv0h1KcQSXZlcRUSmPw=".lb_decrypt(),
            /*引导页3-点击*/"ZvLNksaYsrTq9Z+28k+AcI03np7fGCLrADObTUyXD/Q=".lb_decrypt(),
        ]
    }

    enum Subscription {
        static let show = /*订阅页-展示*/"9phGLjTGEZnK3tng6bVpOJYFv8tKvHd8HgZITXYDxao=".lb_decrypt()
        static let agreement = /*协议勾选*/"XScQrvzO1O3odESt5le2Ig==".lb_decrypt()
        static let continueClick = /*点击继续*/"bYgyu/Xkv2KIzlDpJ8eXsw==".lb_decrypt()
        static let launchPay = /*拉起支付*/"qVWvUl/Llt1u6rNXgmMQCQ==".lb_decrypt()
        static let paySuccess = /*支付成功*/"tZqI4aBgHqAYyvuPG39vKg==".lb_decrypt()
        static let payCancel = /*放弃支付*/"X+kDDqFj1/T3eTUCOnBkHg==".lb_decrypt()
        static let payFail = /*支付失败*/"oOHtOU1xwub9tBaZgHPz9g==".lb_decrypt()
        static let back = /*返回*/"NLQ6fnoGTEpsIG1i002tjA==".lb_decrypt()
        static let restore = /*恢复订阅*/"mo+wmhvpC8piqOjDHuIhZQ==".lb_decrypt()

        static let entranceFirstLaunch = /*首次启动*/"p0kA9OfU1kKFnf03QsDhbg==".lb_decrypt()
        static let entranceSecondLaunch = /*二次启动*/"BWBnUtPe8s2yaA83ORIEAg==".lb_decrypt()
    }

    enum Paywall {
        static let show = /*付费页-展示*/"BJZHxW5G4AB2flJReVr9UzsQlC3QYuHrOkEyfnb4Nlc=".lb_decrypt()
        static let agreement = /*协议勾选*/"XScQrvzO1O3odESt5le2Ig==".lb_decrypt()
        static let continueClick = /*点击继续*/"bYgyu/Xkv2KIzlDpJ8eXsw==".lb_decrypt()
        static let launchPay = /*拉起支付*/"qVWvUl/Llt1u6rNXgmMQCQ==".lb_decrypt()
        static let paySuccess = /*支付成功*/"tZqI4aBgHqAYyvuPG39vKg==".lb_decrypt()
        static let payCancel = /*放弃支付*/"X+kDDqFj1/T3eTUCOnBkHg==".lb_decrypt()
        static let payFail = /*支付失败*/"oOHtOU1xwub9tBaZgHPz9g==".lb_decrypt()
        static let back = /*返回*/"NLQ6fnoGTEpsIG1i002tjA==".lb_decrypt()
        static let restore = /*恢复订阅*/"mo+wmhvpC8piqOjDHuIhZQ==".lb_decrypt()
    }

    enum Retention {
        static let feedbackShow = /*反馈弹窗-展示*/"y+jOLiyBjTjxTYMiarA2SRl6GcgREvd7C/ou8HTOt38=".lb_decrypt()
        static let feedbackSwitchReason = /*切换选中原因*/"p29lXMtRmt2X4BEWlypTkAO1KDrLfcbPytRJy8ZBgLQ=".lb_decrypt()
        static let feedbackSubmit = /*提交反馈点击*/"671tW5w4RkmnOMVYTOb4ovtzzbX4seQk23J8XGjCOUk=".lb_decrypt()
        static let feedbackUncheckRemind = /*取消下次提醒我*/"9di44OWgmjpN0g2fhs+05E25Ur3affp6NtP284rCtAg=".lb_decrypt()
        static let feedbackCheckRemind = /*勾选下次提醒我*/"L2268Hz8eKVo/bmfpvYu1VNIxMwqAFWkmi7Tf3Wb5eM=".lb_decrypt()
        static let feedbackClose = /*关闭弹窗*/"xNqC/r+vUtd2oHWi2T7laA==".lb_decrypt()
        static let feedbackNotNow = /*反馈弹窗-暂不需要*/"moOkGeLq1M3Yw4LLd3QqHtmmp+X/UvQ1V9O43x9rd5E=".lb_decrypt()

        static let offerShow = /*挽留弹窗展示*/"lyBlOwA8A/bpSlDad7pQigfy5kQVED2wORLG8EOnDN0=".lb_decrypt()
        static let offerClose = /*关闭挽留弹窗*/"Ki4P/xk68tJAS8ZtCsVlb5g0ljVHrg3ERzxEprDTTXE=".lb_decrypt()
        static let continueClick = /*点击继续*/"bYgyu/Xkv2KIzlDpJ8eXsw==".lb_decrypt()
        static let launchPay = /*拉起支付*/"qVWvUl/Llt1u6rNXgmMQCQ==".lb_decrypt()
        static let paySuccess = /*支付成功*/"tZqI4aBgHqAYyvuPG39vKg==".lb_decrypt()
    }

    enum FakeTrial {
        static let startMeasureTap = /*点击开始测量*/"HNor4JAthUZYYMGqMzQAmty52AL3+xYEJbW90BXACQM=".lb_decrypt()
        static let preReadShow = BloodTab.preReadShow
        static let preReadAgree = BloodTab.preReadAgree
        static let measuringShow = BloodTab.measuringShow
        static let analyzingShow = BloodTab.analyzingShow
        static let reportShow = BloodTab.reportShow
        static let reportRetest = BloodTab.reportRetest
        static let reportBackHome = BloodTab.reportBackHome
        static let unlockScore = /*解锁会员-测量得分*/"5VZLv8856cvLJ6K5ntW6rt2PuSrcpsNMVlOLSATw0so=".lb_decrypt()
        static let unlockBloodPressure = /*解锁会员-血压区域*/"kYQKPaqBZLDXidNifPUXDcmx2SmZ0BQ803i8pcRAwZk=".lb_decrypt()
        static let unlockStress = /*解锁会员-压力*/"FyYF2BJmOm6g/gAiU5QTOxrsit309vSs1FoSXLYAO68=".lb_decrypt()
        static let unlockCardio = /*解锁会员-心血管健康*/"wxmpiwgkM9Gfnqn5zwxmWhY9x9hy2XwfyuL0fuJfyME=".lb_decrypt()
        static let launchPay = Paywall.launchPay
        static let paySuccess = /*付费成功*/"DpY2CROwmch5ufbLNXf0BQ==".lb_decrypt()
    }

    enum BloodTab {
        static let tabShow = /*tab展示*/"Ivg2d+HS9BRjhAaPWsMcwQ==".lb_decrypt()
        static let startMeasureTap = /*点击现在开始侧脸*/"PrembOxWSY7fggO/n9nqZVbL+7CiJXhzHa1k3wq1WJ0=".lb_decrypt()
        static let preReadShow = /*检测前必读-展示*/"i+lNcZWMmDCKkEz5uKiB69V2Bn4m8NhTNd4v/rKM+vs=".lb_decrypt()
        static let preReadAgree = /*检测前必读-同意*/"i+lNcZWMmDCKkEz5uKiB60QBK/2m1cansKI/Yuk6Bns=".lb_decrypt()
        static let measuringShow = /*测量中-展示*/"ULuBG4PNXP/jYQ/nSqSZLTY0W1VlTDAF5bJ+ocVkuHU=".lb_decrypt()
        static let analyzingShow = /*结果分析页-展示*/"2otCnm6a0Qx5pLRUSBmf8phxnWww/0UpzIQovsqQPHU=".lb_decrypt()
        static let reportShow = /*报告结果-展示*/"1kzJEV9AwXUWB6MIKvz9Z0FQ1/GixvQnruqIGxKe4Is=".lb_decrypt()
        static let reportRetest = /*报告结果-再测一次*/"YR/ik+tDRRc2ZtPJBNHZaigwmlAyIsL/8EVfwrbsmis=".lb_decrypt()
        static let reportBackHome = /*报告结果-返回首页*/"1jltwRaN/0CI43OgNE+BwFp9Cv0BPlhX+w7QMuOVoM0=".lb_decrypt()
        static let historyViewAll = /*历史报告-查看全部*/"wjDErUp2N1TWt2bFBKgEXoYpFMWY1hZY8Yoli3ycT10=".lb_decrypt()
        static let historyShow = /*历史报告-展示*/"Pa4tdgN6po2smia1+tiYjNeK1ZelMgD1UyX2gA0ZdS8=".lb_decrypt()
        static let principleShow = /*技术原理-展示*/"sJZPfkuWtj7qTdTmVQlbuYxxX685joQU6xiugcik+jk=".lb_decrypt()
    }
}
