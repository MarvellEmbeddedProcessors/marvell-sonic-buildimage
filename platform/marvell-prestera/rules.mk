include $(PLATFORM_PATH)/sai.mk
include $(PLATFORM_PATH)/docker-syncd-mrvl-prestera.mk
include $(PLATFORM_PATH)/docker-syncd-mrvl-prestera-rpc.mk
include $(PLATFORM_PATH)/docker-saiserver-mrvl-prestera.mk
include $(PLATFORM_PATH)/libsaithrift-dev.mk
include $(PLATFORM_PATH)/one-image.mk
include $(PLATFORM_PATH)/platform-marvell.mk
ifeq ($(CONFIGURED_ARCH),$(filter $(CONFIGURED_ARCH),arm64 armhf))
include $(PLATFORM_PATH)/mrvl-prestera.mk
include $(PLATFORM_PATH)/platform-nokia.mk
endif

SONIC_ALL += $(SONIC_ONE_IMAGE) \
             $(DOCKER_FPM) 	\
             $(DOCKER_SYNCD_MRVL_RPC)

ifneq ($(BUILD_MRVL_PRESTERA_PSAI_VS),y)
$(SYNCD)_DEPENDS += $(MRVL_SAI)
$(SYNCD)_UNINSTALLS += $(MRVL_SAI)
endif

ifeq ($(ENABLE_SYNCD_RPC),y)
$(SYNCD)_DEPENDS := $(filter-out $(LIBTHRIFT_DEV),$($(SYNCD)_DEPENDS))
$(SYNCD)_DEPENDS += $(LIBSAITHRIFT_DEV)
endif

# Runtime dependency on mrvl-prestera sai is set only for syncd
ifneq ($(BUILD_MRVL_PRESTERA_PSAI_VS),y)
$(SYNCD)_RDEPENDS += $(MRVL_SAI)
endif

ifeq ($(BUILD_MRVL_PRESTERA_PSAI_VS),y)
include $(PLATFORM_PATH)/sai-psai-vs.mk
$(LIBSAITHRIFT_DEV)_DEPENDS := $(filter-out $(MRVL_SAI),$($(LIBSAITHRIFT_DEV)_DEPENDS))
$(LIBSAITHRIFT_DEV)_DEPENDS += $(MARVELL_PRESTERA_PSAI_VS_LIBSAI)
$(LIBSAITHRIFT_DEV)_RDEPENDS := $(filter-out $(MRVL_SAI),$($(LIBSAITHRIFT_DEV)_RDEPENDS))
$(LIBSAITHRIFT_DEV)_RDEPENDS += $(MARVELL_PRESTERA_PSAI_VS_LIBSAI)
include $(PLATFORM_PATH)/onie.mk

include $(PLATFORM_PATH)/../vs/platform-modules-vs.mk
$(VS_PLATFORM_MODULE)_SRC_PATH := $(PLATFORM_PATH)/../vs/sonic-platform-modules-vs

$(SYNCD)_DEPENDS += $(MARVELL_PRESTERA_PSAI_VS_LIBSAI)
$(SYNCD)_RDEPENDS += $(MARVELL_PRESTERA_PSAI_VS_LIBSAI)
$(SYNCD)_UNINSTALLS += $(MARVELL_PRESTERA_PSAI_VS_LIBSAI)
$(addsuffix -install,$(addprefix $(DEBS_PATH)/,$(LIBSAIVS) $(LIBSAIVS_DEV))): | $(addprefix $(DEBS_PATH)/,$(SYNCD))
include $(PLATFORM_PATH)/docker-syncd-marvell-prestera-psai-vs.mk
include $(PLATFORM_PATH)/one-image-psai-vs.mk
include $(PLATFORM_PATH)/kvm-image-psai-vs.mk

SONIC_ALL += $(SONIC_MARVELL_PRESTERA_PSAI_VS_ONE_IMAGE) \
             $(SONIC_MARVELL_PRESTERA_PSAI_VS_KVM_IMAGE)
endif
