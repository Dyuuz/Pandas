
FROM python:3.6-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /testbed

# Copy all source files
COPY . .

# Install numpy first with the required version
RUN pip install --no-cache-dir 'numpy==1.13.3'

# Install other build dependencies with specific Cython version
RUN pip install --no-cache-dir \
    setuptools \
    wheel \
    'cython==0.29.21' \
    versioneer \
    'python-dateutil>=2.5.0' \
    'pytz>=2011k' \
    tempita

# Clean any partial builds
RUN python setup.py clean --all

# Set Cython and build environment variables
ENV CFLAGS="-DCYTHON_USE_TYPE_SPECS=1" \
    CYTHONIZE="1" \
    PANDAS_CI="1" \
    CYTHON_LANGUAGE_LEVEL="3" \
    NPY_NO_DEPRECATED_API="NPY_1_7_API_VERSION" \
    WITH_CYTHON="1" \
    PYTHONPATH="/testbed"

# Create Cython directives file with safer settings
RUN echo "# cython: language_level=3" > cython.pxi && \
    echo "# cython: boundscheck=False" >> cython.pxi && \
    echo "# cython: wraparound=False" >> cython.pxi && \
    echo "# cython: cdivision=True" >> cython.pxi && \
    echo "# cython: nonecheck=False" >> cython.pxi && \
    echo "# cython: initializedcheck=False" >> cython.pxi && \
    echo "# cython: with_gil=True" >> cython.pxi

ENV CFLAGS="-Wno-error=cpp"

# Build and install pandas
RUN python setup.py build_ext --inplace --force && \
    python setup.py develop

# Install test dependencies including hypothesis with a specific version, jinja2, and nose
RUN pip install --no-cache-dir pytest pytest-xdist 'hypothesis==4.57.1' jinja2 nose

# Create output directory
RUN mkdir -p /dodo_agent_outputs

# Command to run specific tests
CMD pytest \
    pandas/tests/test_indexing.py \
    pandas/tests/test_frame.py \
    -v -rA --tb=long -p no:cacheprovider --disable-warnings \
    --junitxml=/dodo_agent_outputs/test-results.xml

