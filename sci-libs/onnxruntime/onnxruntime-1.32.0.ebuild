# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )

inherit cmake edo flag-o-matic python-r1

EIGEN_COMMIT="1d8b82b0740839c0de7f1242a3585e3390ff5f33"

DESCRIPTION="Cross-platform, high performance ML inferencing and training accelerator"
HOMEPAGE="
	https://onnxruntime.ai
	https://github.com/microsoft/onnxruntime
"
SRC_URI="
	https://sourceforge.net/projects/onnx-runtime.mirror/files/v${PV}/ONNX%20Runtime%20v${PV}%20source%20code.tar.gz/download -> ${P}.tar.gz
	https://gitlab.com/libeigen/eigen/-/archive/${EIGEN_COMMIT}/eigen-${EIGEN_COMMIT}.tar.bz2 -> eigen-3.4.0_p20250216.tar.bz2
        https://github.com/abseil/abseil-cpp/archive/refs/tags/20250814.0.zip -> abseil-cpp-20250814.0.zip
	https://github.com/google/re2/archive/refs/tags/2024-07-02.zip -> re2-2024-07-02.zip
	https://github.com/protocolbuffers/protobuf/releases/download/v33.6/protobuf-33.6.tar.gz
	https://github.com/HowardHinnant/date/archive/refs/tags/v3.0.1.zip -> howardhinnant-date-v3.0.1.zip
	https://github.com/boostorg/mp11/archive/refs/tags/boost-1.82.0.zip -> boost-mp11-1.82.0.zip
	https://github.com/nlohmann/json/archive/refs/tags/v3.11.3.zip -> nlohmann-json-v3.11.3.zip
	https://github.com/pytorch/cpuinfo/archive/66ee79c038d70dad9f08705b2c9b3e58f6d8f512.zip -> pytorch-cpuinfo-66ee79c038d70dad9f08705b2c9b3e58f6d8f512.zip
	https://github.com/microsoft/GSL/archive/refs/tags/v4.2.1.zip -> microsoft-GSL-v4.2.1.zip
	https://github.com/google/flatbuffers/archive/refs/tags/v23.5.26.zip -> google-flatbuffers-v23.5.26.zip
	https://github.com/pybind/pybind11/archive/refs/tags/v3.0.2.zip -> pybind-pybind11-v3.0.2.zip
	https://github.com/onnx/onnx/archive/refs/tags/v1.23.2.zip -> onnx-v1.23.2.zip
	https://github.com/dmlc/dlpack/archive/84d107bf416c6bab9ae68ad285876600d230490d.zip -> dmlc-dlpack-84d107bf416c6bab9ae68ad285876600d230490d.zip

"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="python test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-cpp/abseil-cpp:=
	dev-libs/cpuinfo
	dev-libs/protobuf:=
	dev-libs/re2:=
	sci-ml/onnx[disableStaticReg]

	python? (
		${PYTHON_DEPS}
		dev-python/coloredlogs[${PYTHON_USEDEP}]
		dev-python/flatbuffers[${PYTHON_USEDEP}]
		>=dev-python/numpy-2[${PYTHON_USEDEP}]
		dev-python/packaging[${PYTHON_USEDEP}]
		dev-python/protobuf[${PYTHON_USEDEP}]
		dev-python/sympy[${PYTHON_USEDEP}]
		sci-ml/onnx[${PYTHON_USEDEP}]
	)
"
DEPEND="
	${RDEPEND}
	dev-cpp/ms-gsl
	dev-cpp/nlohmann_json
	dev-cpp/safeint
	dev-libs/boost
	dev-libs/date
	dev-libs/flatbuffers

	python? (
		dev-python/pybind11[${PYTHON_USEDEP}]
		sci-libs/dlpack
	)
"
BDEPEND="
	${PYTHON_DEPS}

	test? (
		dev-cpp/gtest
		$(python_gen_any_dep 'sci-ml/onnx[${PYTHON_USEDEP}]')

		python? ( dev-python/pytest[${PYTHON_USEDEP}] )
	)
"

PATCHES=(
	"${FILESDIR}/${PN}-1.22.2-relax-the-dependency-on-flatbuffers.patch"
	"${FILESDIR}/${PN}-1.24.4-no-werror.patch"
	"${FILESDIR}/${PN}-1.26.0-r1-prevent-generation-of-PIE.patch"
)


src_unpack() {
	default_src_unpack
	local ort_src=( "${WORKDIR}"/microsoft-onnxruntime-* )
	[[ -d "${ort_src[0]}" ]] && S="${ort_src[0]}"


	sed -i \
	-e "s|https://github.com/abseil/abseil-cpp/archive/refs/tags/20250814.0.zip|file://${DISTDIR}/abseil-cpp-20250814.0.zip|g" \
	-e "s|https://github.com/google/re2/archive/refs/tags/2024-07-02.zip|file://${DISTDIR}/re2-2024-07-02.zip|g" \
	-e "s|https://github.com/protocolbuffers/protobuf/releases/download/v33.6/protobuf-33.6.tar.gz|file://${DISTDIR}/protobuf-33.6.tar.gz|g" \
	-e "s|https://github.com/HowardHinnant/date/archive/refs/tags/v3.0.1.zip|file://${DISTDIR}/howardhinnant-date-v3.0.1.zip|g" \
	-e "s|https://github.com/boostorg/mp11/archive/refs/tags/boost-1.82.0.zip|file://${DISTDIR}/boost-mp11-1.82.0.zip|g" \
	-e "s|https://github.com/nlohmann/json/archive/refs/tags/v3.11.3.zip|file://${DISTDIR}/nlohmann-json-v3.11.3.zip|g" \
	-e "s|https://github.com/pytorch/cpuinfo/archive/66ee79c038d70dad9f08705b2c9b3e58f6d8f512.zip|file://${DISTDIR}/pytorch-cpuinfo-66ee79c038d70dad9f08705b2c9b3e58f6d8f512.zip|g" \
	-e "s|https://github.com/microsoft/GSL/archive/refs/tags/v4.2.1.zip|file://${DISTDIR}/microsoft-GSL-v4.2.1.zip|g" \
	-e "s|https://github.com/google/flatbuffers/archive/refs/tags/v23.5.26.zip|file://${DISTDIR}/google-flatbuffers-v23.5.26.zip|g" \
	-e "s|https://github.com/pybind/pybind11/archive/refs/tags/v3.0.2.zip|file://${DISTDIR}/pybind-pybind11-v3.0.2.zip|g" \
	-e "s|https://github.com/onnx/onnx/archive/refs/tags/v1.23.2.zip|file://${DISTDIR}/onnx-v1.23.2.zip|g" \
	-e "s|https://github.com/dmlc/dlpack/archive/84d107bf416c6bab9ae68ad285876600d230490d.zip|file://${DISTDIR}/dmlc-dlpack-84d107bf416c6bab9ae68ad285876600d230490d.zip|g" \
	"${WORKDIR}"/*/cmake/deps.txt || die "Failed to patch dependency URLs in deps.txt"



}





S="${WORKDIR}/microsoft-onnxruntime-fab30a4"
CMAKE_USE_DIR="${S}/cmake"

# The `$(python_get_sitedir)/onnx/onnx-ml.proto` file is used during tests
python_check_deps() {
	! use test && return 0
	python_has_version "sci-ml/onnx[${PYTHON_USEDEP}]"
}


src_prepare() {
	cmake_src_prepare

	sed -i 's/MAP_IMPORTED_CONFIG_RELWITHDEBINFO Release/MAP_IMPORTED_CONFIG_RELWITHDEBINFO RelWithDebInfo/g' \
		cmake/onnxruntime_providers_openvino.cmake || die
}



src_configure() {
	# Python is used at build time unconditionally
	python_setup

	local mycmakeargs=(
		-Donnxruntime_BUILD_SHARED_LIB=on
		-Donnxruntime_USE_TELEMETRY=OFF
      	        -DBUILD_SHARED_LIBS=OFF
                -DONNX_BUILD_SHARED_LIBS=OFF
       	        -DONNX_USE_LITE_PROTO=OFF
                -Donnxruntime_USE_FULL_PROTOBUF=ON
                -Donnxruntime_PREFER_SYSTEM_LIB=OFF
                -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER
                -DCMAKE_DISABLE_FIND_PACKAGE_absl=TRUE
                -DCMAKE_DISABLE_FIND_PACKAGE_re2=TRUE
                -DCMAKE_DISABLE_FIND_PACKAGE_Protobuf=TRUE
                -DCMAKE_CXX_VISIBILITY_PRESET=default
		-Donnxruntime_BUILD_UNIT_TESTS=$(usex test)
		-Donnxruntime_ENABLE_PYTHON=$(usex python)
		-Donnxruntime_USE_OPENVINO=ON
		-Donnxruntime_USE_OPENVINO_GPU=ON
		-Donnxruntime_USE_OPENVINO_CPU=ON
		-DOpenVINO_DIR="${ESYSROOT}/usr/$(get_libdir)/cmake/openvino"

		# This is required until a newer version of Eigen3 comes out
		-DFETCHCONTENT_SOURCE_DIR_EIGEN3="${WORKDIR}/eigen-${EIGEN_COMMIT}"


		-Wno-dev
	)

	append-ldflags -Wl,-z,noexecstack

	if use python; then
		python_foreach_impl cmake_src_configure
	else
		cmake_src_configure
	fi
}

src_compile() {
	if use python; then
		python_foreach_impl cmake_src_compile
	else
		cmake_src_compile
	fi
}

# Adapted from `run_onnxruntime_tests` in `tools/ci_build/build.py`
python_test() {
	cd "${BUILD_DIR}" || die
	epytest --pyargs \
		onnxruntime_test_python.py \
		onnxruntime_test_python_backend.py \
		onnxruntime_test_python_mlops.py \
		onnxruntime_test_python_sparse_matmul.py
}

src_test() {
	# https://bugs.gentoo.org/975584
	local GTEST_SKIP_TESTS=(
		"ActivationOpNoInfTest.Softsign"
		"ConvTransposeTest.ConvTranspose_InvalidKernelShape"
		"GraphTransformationTests.GatherToSliceFusion"
		"LabelEncoder.RejectsInMemoryExternalDataInKeysTensorOpset4"
		"MLOpTest.TreeEnsembleRegressorRejectsInMemoryExternalDataInTensorAttribute"
		"MLOpTest.TreeEnsembleRejectsInMemoryExternalDataInTensorAttribute"
		"NhwcTransformerTests.ConvFloat_UsesNhwcOnlyWithKleidi"
		"Random.MultinomialDefaultDType"
		"Random.MultinomialGoodCase"
		"SamplingTest.Gpt2Sampling_CPU"
		"SignalOpsTest.DFT17_2D_complex_onesided_inverse"
		"SignalOpsTest.DFT17_IRFFT_naive"
		"SignalOpsTest.DFT17_IRFFT_radix2"
		"SignalOpsTest.DFT17_RFFT_IRFFT_roundtrip"
		"SignalOpsTest.DFT20_2D_complex_onesided_inverse"
		"SignalOpsTest.DFT20_IRFFT_naive"
		"SignalOpsTest.DFT20_IRFFT_radix2"
		"SignalOpsTest.DFT20_IRFFT_underprovided_spectrum_prime"
		"SignalOpsTest.DFT20_RFFT_IRFFT_roundtrip"
	)
	local -x GTEST_FILTER="*:-$(IFS=':'; echo "${GTEST_SKIP_TESTS[*]}")"

	if use python; then
		python_foreach_impl cmake_src_test
		python_foreach_impl python_test
	else
		cmake_src_test
	fi
}

# There is some custom logic in `setup.py`
python_install() {
	cd "${BUILD_DIR}" || die
	edo "${EPYTHON}" ../setup.py install \
		--prefix="${EPREFIX}/usr" \
		--root="${D}"

	rm -rf "${D}/$(python_get_sitedir)"/*.egg-info || die
	python_optimize
}

src_install() {
	if use python; then
		python_foreach_impl cmake_src_install
		python_foreach_impl python_install
	else
		cmake_src_install
	fi

	einstalldocs
}
